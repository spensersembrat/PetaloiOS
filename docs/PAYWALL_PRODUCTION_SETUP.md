# Paywall Production Setup

Step-by-step procedure to take the paywall from "scaffolded" to "real users
can subscribe." Three dashboards must be configured in order: **App Store
Connect → RevenueCat → Superwall**. Skipping any step means the paywall
either won't appear or won't be able to take payment.

The code is already wired correctly. This document is purely the dashboard
+ key-management work the founder has to do.

---

## Architecture recap

```
  App Store Connect  ──products──▶  RevenueCat  ──offerings──▶  Petalo iOS
  (the actual billing)              (entitlement state)         (PaywallService)

                                         ▲
                                         │ PurchaseController bridge
                                         │
                                    Superwall
                                  (paywall UI)
```

- **App Store Connect** owns the subscription products and money flow.
- **RevenueCat** owns entitlement state (`petalo_pro` active/inactive).
- **Superwall** owns the paywall UI and A/B variants.
- **Petalo iOS** registers placements via `PaywallService.shared.present(...)`.
  When Superwall presents a paywall, the user's tap on "Subscribe" goes
  through Superwall → `RevenueCatPurchaseController` → RevenueCat →
  StoreKit. RevenueCat then notifies us, we update entitlement, and
  Superwall dismisses the paywall.

---

## Step 1 — App Store Connect

> Goal: two real subscription products that match the IDs the code expects.

1. Sign in to [appstoreconnect.apple.com](https://appstoreconnect.apple.com).
2. Apps → Petalo. (Create the app record first if not present; bundle ID
   must match `spensersembrat.Petalo` — see `Config/Shared.xcconfig`.)
3. Sidebar → **Monetization → Subscriptions**.
4. Create subscription group **`Petalo Pro`** (or reuse if exists).
5. Inside the group, create two auto-renewable subscriptions:

   | Reference Name  | Product ID            | Duration | Price       | Intro offer            |
   | --------------- | --------------------- | -------- | ----------- | ---------------------- |
   | Petalo Annual   | `petalo.annual.v1`    | 1 Year   | $79.00 USD  | 3-day free trial       |
   | Petalo Monthly  | `petalo.monthly.v1`   | 1 Month  | $14.99 USD  | none                   |

   Product IDs must match exactly — they're hard-referenced by the local
   `Petalo.storekit` fallback and by the RC offering you'll set up next.
6. For each product, fill in:
   - Localization (display name + description, see `Petalo.storekit` for
     the strings we already drafted)
   - Pricing (use the table above for USD; configure all storefronts you
     want to ship in or set to "automatic price tier")
   - Review screenshot (1290×2796 or 1242×2208 of the paywall)
7. Status will be **"Ready to Submit"** once everything is filled in.
   Products don't go live until the app is approved, but RevenueCat can
   read them once they're in this state.

**Sandbox testing**

- App Store Connect → **Users and Access → Sandbox Testers** → create a
  fresh Apple ID (use a `+sandbox@yourdomain.com` alias).
- On your test device: Settings → App Store → Sandbox Account → sign in
  with the sandbox tester.
- **Do NOT sign the sandbox tester into iCloud or anything else** — it
  will lock the account out of the App Store sandbox.

---

## Step 2 — RevenueCat

> Goal: a `default` offering with `$rc_annual` + `$rc_monthly` packages
> mapped to the ASC products, and a `petalo_pro` entitlement attached to
> both. The `appl_…` SDK key from this project goes in `Local.xcconfig`.

1. Sign in to [app.revenuecat.com](https://app.revenuecat.com).
2. Create a project named **Petalo** (or reuse).
3. **Apps → Add new app → iOS**.
   - Bundle ID: `spensersembrat.Petalo` (must match Step 1)
   - App Store Connect App-Specific Shared Secret: generate in ASC
     (App → App Information → App-Specific Shared Secret) and paste here.
     This is what lets RC validate receipts against Apple's servers.
4. **Products → + New** (do this twice, once per ASC product):
   - Identifier: `petalo.annual.v1` → tap "Import from App Store" if you
     linked ASC; otherwise paste the ID manually.
   - Identifier: `petalo.monthly.v1` → same.
5. **Entitlements → + New**:
   - Identifier: **`petalo_pro`** (must match `SubscriptionService.entitlementID`).
   - Attach both products from step 4.
6. **Offerings → + New**:
   - Identifier: **`default`** (RC's canonical name; matches `loadOffering()`'s
     `offerings.current` default).
   - Add package **`$rc_annual`** → product `petalo.annual.v1`.
   - Add package **`$rc_monthly`** → product `petalo.monthly.v1`.
   - Mark this offering as **Current**.
7. **API keys** (sidebar → **Project Settings → API keys**):
   - Copy the **Public app-specific SDK key** for iOS — the one prefixed
     `appl_…`. (Do NOT grab a `test_…` Test Store key or any `sk_…` secret
     key. `SubscriptionService.configure()` will refuse to start with a
     secret key.)
   - Open `Petalo/Petalo/Config/Local.xcconfig` and replace
     `REVENUECAT_API_KEY = …` with this value.

**Verify before continuing**: build + run in DEBUG with the key swapped.
On boot you should see in the Xcode console:

```
SubscriptionService: detected production RevenueCat key (appl_).
SubscriptionService: entitlement active = false
```

If you see "Test Store key" you grabbed the wrong key.

---

## Step 3 — Superwall

> Goal: a campaign that shows a paywall for placement `paywall_post_first_photo`
> (and the other registered placements), wired to the same RC products via
> Superwall's RevenueCat integration. The iOS `pk_…` key goes in `Local.xcconfig`.

1. Sign in to [superwall.com/dashboard](https://superwall.com/dashboard).
2. Apps → Petalo (create if needed). Platform: **iOS**.
3. **Settings → Integrations → RevenueCat** → paste your RC project's
   **Public API key** (the same `appl_…` from Step 2). This is what lets
   Superwall fetch product metadata + know who's entitled.
4. **Products → Sync from RevenueCat**. You should see `petalo.annual.v1`
   and `petalo.monthly.v1` appear.
5. **Paywalls → + New paywall**. Use the visual editor to design the
   paywall (or pick a template and re-skin to Petalo's cream/peach palette
   from `Brand §4.1` + `Brand §9.2`). Wire the "Subscribe" button to the
   annual product; add a "Maybe later" / "Monthly" option if desired.
6. **Campaigns → + New campaign**:
   - Placements: register the four names the code uses
     (`PaywallService.Placement`):
     - `paywall_post_first_photo` — primary post-onboarding (REQUIRED)
     - `paywall_post_quiz` — optional alt placement (Flows §5.4)
     - `paywall_softkill_relaunch` — recurring re-paywall on cold launch
       (Flows §3 — F-SOFTKILL)
     - `paywall_resubscribe` — Settings → Subscription tap
   - Audience filter: start with **all users**; add country/device filters
     later as you instrument the conversion funnel.
   - Paywall: the one you built in step 5.
   - Feature gating: **Gated** (don't let users past the paywall without
     purchase). The local `PaywallView` IS the fallback if Superwall has
     no paywall configured for the placement — but for production you
     want every placement covered in the dashboard.
7. **Settings → Keys** → copy the **public iOS API key**, prefixed
   `pk_…`. (Do NOT grab the `sk_…` secret key — `PaywallService.configure()`
   will refuse to start with a secret key. The Local.xcconfig file
   currently contains a secret key — that's the bug that's been silently
   breaking Superwall on every launch.)
   Replace `SUPERWALL_API_KEY = …` in `Local.xcconfig`.

**Verify**: build + run. On boot you should see:

```
PaywallService: configured with RevenueCat purchase controller.
```

If you see "SuperwallAPIKey looks like a SECRET key (sk_…)" — you grabbed
the wrong key from Superwall.

---

## Step 4 — End-to-end test

Once all three dashboards are configured and `Local.xcconfig` has both
real keys:

1. Run the app on a **physical device** (not the simulator — sandbox
   purchases require a real device with a sandbox Apple ID signed in).
2. Walk through onboarding to the primary paywall.
3. The Superwall paywall should slide up over the local PaywallView.
4. Tap "Subscribe" → StoreKit sandbox sheet → confirm with Touch ID/Face ID
   → Superwall dismisses → AppRouter routes to `.mainTabs`.
5. Force-quit + relaunch → cold-launch boot route should send you straight
   to `.mainTabs` (`hasActiveEntitlement` is now true).
6. Settings → Subscription → Manage → cancel. Force-quit + relaunch.
   You should be routed to `.softKillPaywall`.

If step 4's purchase succeeds but step 5 still shows the paywall:
RevenueCat is not seeing the purchase. Most common cause: the ASC
shared secret in RC (step 2.3) is wrong or missing.

---

## Common failure modes

| Symptom                                          | Cause                                                            | Fix                                                     |
| ------------------------------------------------ | ---------------------------------------------------------------- | ------------------------------------------------------- |
| Superwall paywall never appears                  | `SUPERWALL_API_KEY` is `sk_…` (secret), or key is missing       | Replace with `pk_…` from Superwall dashboard Settings → Keys |
| RC log: "No packages found for `$rc_annual`"     | RC offering doesn't have the `$rc_annual` package configured     | Step 2.6 — add the package and mark offering as Current |
| "No active account" / ASDErrorDomain 509         | No sandbox Apple ID signed in OR running on simulator            | Sandbox tester in Settings → App Store, run on device   |
| Local PaywallView shows even with prod keys      | Superwall has no paywall configured for the placement            | Step 3.6 — add the placement to a campaign + paywall    |
| Purchase succeeds but entitlement stays inactive | ASC App-Specific Shared Secret missing from RC                   | Step 2.3 — generate in ASC, paste into RC app config    |
| Crash on launch in Release: "Purchases not configured" | `Local.xcconfig` doesn't ship in Release; Release.xcconfig has PLACEHOLDER | Inject keys via Xcode Cloud env vars or Release.xcconfig |

---

## Production deploy checklist (before submitting to App Review)

- [ ] All four placements have paywalls configured in Superwall dashboard
- [ ] Subscription products are submitted with the app binary in ASC
      (they review together, not separately)
- [ ] Privacy Policy URL in `LegalLinks.privacyPolicy` resolves to a real page
- [ ] Terms of Service URL in `LegalLinks.termsOfService` resolves to a real page
      (Apple's standard EULA at
      https://www.apple.com/legal/internet-services/itunes/dev/stdeula/
      is acceptable if you don't have a custom one)
- [ ] Release.xcconfig has the real `appl_…` and `pk_…` keys
      (or, better: pull them from Xcode Cloud env vars)
- [ ] Telemetry funnel verified: `paywall_viewed` → `paywall_cta_tapped` →
      `trial_started` events landing in TelemetryDeck
- [ ] Restore Purchases works on a fresh install of the same Apple ID
