# Petalo — Pre-Engineering Checklist

> **Audience:** founder + downstream agents about to start the build.
> **Purpose:** the punchlist of everything that needs a decision or asset before the engineering agent can ship Petalo v1.
> **How to read:** items are tagged **P0** (blocks engineering kickoff), **P1** (parallel with engineering — won't block but must arrive within the first 1–2 weeks), **P2** (spec gaps — engineering can build around the suggested default but final answers needed before App Store submission). Every item has a suggested default — accept it, override it, or flag it as needing more thought.
> **Status:** v1, draft. Update inline as decisions land.
> **Last updated:** 2026-05-18

---

## 0. The 90-second summary

Engineering can begin **today** on: the four-tab app shell, the AppRouter + splash + onboarding scaffolding, the SwiftData models, the photo capture flow, the `HapticEngine` + AHAP catalog, the Today / Timeline / Learn / Settings tab skeletons, and the Superwall + RevenueCat integration plumbing.

The items below surface as soon as engineering moves past those foundations into the parts of the app that need **content** and **business decisions**.

The three true P0 blockers:

1. **Personalization algorithm** (P0-1) — the math that makes `S-OB-09` actually personalized. This is the product.
2. **Final pricing** (P0-2) — StoreKit Connect registration has a 1–2 day lag; we don't want this as a critical-path item three weeks in.
3. **Education content TOC** (P0-3) — the Learn tab cannot ship empty.

Everything else can be parallel-tracked. The longest-lead-time items are **legal copy** and **App Store assets** (especially screenshots) — start those early.

---

## 1. P0 — Critical blockers

### P0-1. Personalization algorithm
- **What:** the math that turns `weeksPostpartum + factors[]` into the three labeled marks on `S-OB-09` (you-are-here, most-stabilize-by, most-see-regrowth-by) AND the milestone detection thresholds for M4 (past peak), M5 (stabilization), M6 (regrowth).
- **Why it matters:** this IS the product. The "aha" moment on `S-OB-09` is what the entire TikTok funnel sells.
- **Owner:** founder + (ideally) clinical advisor (per Concept §15 R3).
- **Suggested default — defensible enough for first private TestFlight:**
  - Anchor to Maeda et al. 2024 (Concept §17 ref 3): average onset 2.9 months, peak 4–5 months, regrowth by 8–12 months.
  - Baseline (no factors): `peakWeek = 20`, `stabilizationWeek = 24`, `regrowthWeek = 34`.
  - Per-factor adjustments (additive to both stabilization and regrowth):
    - Breastfeeding: +4 weeks
    - Trouble sleeping: +2 weeks
    - High stress: +2 weeks
    - Iron / Vitamin D low: +3 weeks
    - Thyroid (current or past): +6 weeks
    - Second-or-later baby: −2 weeks
  - All values capped so `stabilizationWeek ≤ 40` and `regrowthWeek ≤ 56`.
- **These are placeholders.** They need clinical sign-off before public release, but they're internally consistent and citation-defensible for build-against-now.

### P0-2. Final pricing & StoreKit Connect registration
- **What:** confirm the three plans, prices, trial length, family sharing toggle, regional anchor. Register the three products in App Store Connect.
- **Why it matters:** App Store Connect product registration has a 1–2 day lag for first-time setup, then Apple takes another ~24h to make the products available to StoreKit sandbox. Superwall + RevenueCat both need real product IDs to test paywalls.
- **Owner:** founder.
- **Suggested defaults (already in Tech §7.2 — confirm or override):**
  - `petalo.annual.v1` — **$79/yr**, 3-day free trial, family sharing **ON**
  - `petalo.monthly.v1` — **$14.99/mo**, no trial, family sharing **OFF** (decoy)
  - `petalo.weekly.v1` — **$4.99/wk**, no trial, family sharing **OFF** (decoy)
- **Open sub-questions:**
  - Introductory offer (e.g., $49 first year)? Default: **no.** Adds psychological complexity to a paywall already doing a lot.
  - Promo codes for advisors / launch crew? Default: **yes.** ~20 codes via App Store Connect; spend on the doula / RN / dermatologist advisor (Concept §15 R3).

### P0-3. Education content table of contents
- **What:** the list of modules, titles, and one-line teasers. Body text + illustrations can come later (per content agent's lane), but engineering needs the TOC to wire the Learn tab.
- **Why it matters:** the Learn tab (`F-EDU`) is one of three tabs — it cannot ship empty.
- **Owner:** content agent + founder.
- **Suggested default — 12 modules, mapped to Flows §12 sections:**

  *What's happening (4):*
  1. "The hormone story — why this is happening"
  2. "Your hair cycle, explained"
  3. "Why month 4 feels the worst"
  4. "How long until it ends?"

  *What actually helps (4):*
  5. "Iron + your hair"
  6. "Sleep + your hair"
  7. "Vitamin D + your hair"
  8. "Scalp care that actually matters"

  *Marketing vs. evidence (2):*
  9. "Nutrafol, Vegamour, and you — what's worth it"
  10. "The supplement aisle you can skip"

  *When to see a dermatologist (2):*
  11. "Red flags worth a 15-minute visit"
  12. "What to say when you go"

---

## 2. P1 — Day-1 dependencies (parallel with engineering)

Start these the day engineering kicks off. None blocks engineering's first 1–2 weeks of work, but all are needed before TestFlight.

### P1-1. Legal copy
- **What:** Terms of Service, Privacy Policy, in-app medical disclaimer.
- **Why:** required for App Store submission. Concept §15 R13 mandates a $200 app-attorney consultation.
- **Owner:** founder + app attorney.
- **Suggested default:** use a privacy-first SaaS ToS template (Termly, iubenda, Termsfeed), customized for the local-first data model. Privacy Policy must explicitly state: no server, no photo upload, opt-in iCloud sync only, and the four named third parties (RevenueCat, Superwall, Sentry, TelemetryDeck). Medical disclaimer: copy RiseCare's language (Concept §15 R5) — *"Petalo is not a medical device. It does not diagnose, treat, cure, or prevent any condition."*

### P1-2. Apple Developer + App Store Connect setup
- **What:** Apple Developer Program enrollment ($99/yr), Team ID, bundle identifier (`app.petalo`), CloudKit container (`iCloud.app.petalo`), App Store Connect app record.
- **Why:** can't ship without these. CloudKit container in particular needs to exist before SwiftData iCloud sync can be tested.
- **Owner:** founder.
- **Suggested default:** bundle `app.petalo`. App name `Petalo`. SKU `petalo-ios-v1`. Primary language English (US).

### P1-3. Style bible + final petal mark
- **What:** the 6–10 reference images + vocabulary list (Brand §7.4 Rule 3) AND the final hand-locked petal mark.
- **Why:** every illustration that ships (~40 static + ~5 Lottie) depends on these.
- **Owner:** founder / design agent.
- **Suggested default:** a 2–4 hour batch curating reference images for the style bible. For the petal mark, generate three Midjourney explorations as concept sketches, then either polish in Photoshop or commission a vector finalization on Dribbble / Fiverr (~$100–300). Don't ship Midjourney output as the petal mark itself (Brand §7.4 Rule 1).

### P1-4. Customer support setup
- **What:** support email address, response cadence SLO, who answers.
- **Why:** App Store requires a contact email. `S-SET-01` Settings → About → "Send feedback (mailto)" needs to land somewhere real.
- **Owner:** founder.
- **Suggested default:** `hello@petaloapp.io` (whatever your domain resolves to). 48-hour response SLO. Founder answers personally for the first 100 customers; reconsider tooling (e.g., HelpScout, Plain) once volume crosses ~50/week.

### P1-5. App attorney consultation
- **What:** a 30-minute consultation with an iOS/SaaS-savvy attorney before submission.
- **Why:** Concept §15 R13. Cheap insurance against medical-claim trouble + ToS / Privacy issues.
- **Owner:** founder.
- **Suggested default:** $200 one-time, ~30 minutes. Sources: AppFigures legal directory, indie iOS Slack communities, /r/iOSProgramming attorney threads.

### P1-6. LLC + business liability insurance
- **What:** LLC formation, business liability policy.
- **Why:** Concept §15 R13.
- **Owner:** founder.
- **Suggested default:** Delaware LLC via Stripe Atlas ($500 one-time + $100/yr) or Wyoming via Northwest ($300/yr). Liability policy via Hiscox or Next Insurance ($500–1K/yr).

### P1-7. SDK account setup
- **What:** create dashboards for Sentry, RevenueCat, Superwall, TelemetryDeck. Issue the engineering API keys/DSNs.
- **Why:** engineering needs them to wire integrations end-to-end.
- **Owner:** founder.
- **Suggested default:** all four offer free tiers at launch volume. Sign up with the support email above; store credentials in 1Password under a "Petalo / vendors" vault. Invite a break-glass second seat (Tech §13).

---

## 3. P2 — Spec gaps (decide along the way)

Engineering can build around defaults. Confirm each before submitting v1.

### P2-1. Onboarding factor weights
See P0-1. The values listed there are placeholders; refine with clinical input. Engineering can hardcode the defaults and swap them with a single PR.

### P2-2. Photo capture technical details
- **Aspect ratio:** **4:3 portrait** (matches iPhone native, leaves room for crop). Lock.
- **Resolution:** native sensor, no downsample. ~12MP, ~3MB JPEG at quality 0.92.
- **EXIF data:** **strip everything before save except orientation.** No location, no device model, no datetime leak (we hold the date in SwiftData).
- **Front vs. back camera default per angle:** front camera for "front of head"; back camera for hairline, part, crown.
- **Shutter input:** on-screen tap + **volume-up as remote shutter** (one-handed reach with the baby in the other arm — load-bearing for our audience).
- **Video:** never. v1.

### P2-3. Milestone detection thresholds
Per P0-1. Suggested defaults derived from the curve:
- **M1** "You started" — first photo captured.
- **M2** "One week down" — second weekly photo captured.
- **M3** "A month of you" — four weekly photos captured within five weeks (one missed week allowed).
- **M4** "You're past the peak" — `weeksPostpartum >= peakWeek + 4` AND `photoCount >= 4`.
- **M5** "It's slowing down" — `weeksPostpartum >= stabilizationWeek` AND `photoCount >= 6`.
- **M6** "It's coming back" — `weeksPostpartum >= regrowthWeek` AND `photoCount >= 8`.

### P2-4. Data model edge cases
- **Multiple photos per week, same angle:** save all, mark the most recent as the "primary" for the timeline grid. Long-press shows all variants.
- **Week numbering:** 1-indexed from the user's onboarding date (not from birth date — too clinical). `week 1` is the week she joined.
- **Time zones:** all dates stored in UTC, displayed in device-local. "Today" defined by device-local midnight.
- **Travel across the international date line:** accept the device-local week; don't try to compensate.

### P2-5. Notification permission rationale screen
Per Flows §15: triggers after `S-PAY-02`, not during onboarding. Suggested copy:
- **Title:** *"One gentle weekly nudge."*
- **Body:** *"We'll remind you once a week — Sunday morning by default — to take your weekly photo. Never more than that, never about anything else. You can turn this off any time."*
- **Primary CTA:** *"Sounds good"* → triggers system prompt.
- **Tertiary:** *"Maybe later"* → does not trigger; can enable in Settings.

### P2-6. Empty state details (per screen)
- **`S-TD-01` (first post-paywall session):** show only the welcome card + "Today's log" card (unlogged) + "This week's photo" card (*"Your week 1 photo is ready when you are"*). No milestone card. No Learn nudge until session 2.
- **`S-TL-01` (zero photos):** single petal mark center + *"You'll see your timeline here once you take your first photo."* + CTA *"Take it"*.
- **`S-TL-01` (one photo):** recovery curve card shows a flat baseline (no area-fill yet). Photo grid shows the one photo. FAB visible.
- **`S-LRN-01`:** always populated (12 modules baked in).

### P2-7. Subscription management deep link
Use `https://apps.apple.com/account/subscriptions` opened via `UIApplication.shared.open(_:)`. Confirmed working iOS 17+.

### P2-8. Feature flags / remote config (beyond paywall)
Beyond Superwall's paywall remote config: **no v1 in-app remote flags.** Force-update on minimum supported version is handled by App Store enforcement, not by an in-app check. Revisit at v1.1 if a need surfaces.

### P2-9. Analytics event taxonomy
Consolidate into a single `AnalyticsEvent` enum in `Core/Analytics/`. Engineering owns this; pull names from the scattered telemetry lines in Flows §3 onwards. Needs no founder input.

### P2-10. App icon variant inventory
- 1024×1024 marketing icon (App Store).
- All iOS app icon sizes (Xcode asset catalog generates from 1024 if `Single Size` is enabled).
- **Tinted variant** (iOS 18+) — single-color version, cream-on-rose.
- **Dark variant** — petal in `Bloom/DustyRose` on `Bloom/Ink` background.
- Settings, Spotlight, and Notifications icons — auto-generated from the marketing icon.

---

## 4. App Store submission prerequisites

Required for v1.0 review. Realistic asset production estimate: **1–2 weeks of focused work.**

| Asset | Spec | Source | Status |
|---|---|---|---|
| App icon set | 1024×1024 + variants (P2-10) | Derived from petal mark | ☐ |
| Screenshots — iPhone 6.9" | 1290×2796, × 10 slots per Brand §17.2 | In-app captures + Bloom hero illustrations | ☐ |
| Screenshots — iPhone 6.5" | 1242×2688, × 10 slots | Same as above | ☐ |
| Screenshots — iPad | n/a for v1 | n/a | n/a |
| App preview video | 15–30s, vertical | Optional — skip for v1 | ☐ |
| App Store description | ~4000 chars | Brand §17.1 draft, polish for v1 | ☐ |
| App Store subtitle (30 chars) | *"Track & Regrow Postpartum Hair"* | Brand §1 | ✓ draft |
| Keywords (100 chars) | comma-separated | ASO agent | ☐ |
| Promotional text (170 chars) | updateable without review | Founder | ☐ |
| Privacy nutrition labels | Filled in App Store Connect | Map Tech §15 | ☐ |
| Age rating | **12+** suggested (citation links open web) — confirm with attorney | Founder + attorney | ☐ |
| Review notes | Test instructions for Apple reviewer | Engineering + founder | ☐ |
| Demo account | n/a — no login | n/a | n/a |
| Privacy Policy URL | Hosted on marketing site | P1-1 | ☐ |
| Terms of Service URL | Hosted on marketing site | P1-1 | ☐ |
| Support URL | Hosted on marketing site | P1-4 | ☐ |
| Marketing URL | Hosted on marketing site (optional) | Founder | ☐ |

---

## 5. Operational setup (parallel with engineering)

Not engineering's work, but it has to happen by launch.

- [ ] Domain registered (`petaloapp.io` or `petalo.co` — Concept §6)
- [ ] Marketing one-pager landing page (carries Privacy, ToS, Support URLs)
- [ ] Email list capture on the landing page (Concept §15 R12 — multi-platform mirroring)
- [ ] TikTok account × 2 (Concept §8 + §15 R12) — handles, profile pics, bios
- [ ] Instagram account — handle, bio, link-in-bio tool (Linktree alt)
- [ ] Pinterest account (Concept §15 R12)
- [ ] **Content production day 1 buffer** — 4 weeks of carousels banked before posting day 1 (Concept §15 R9)
- [ ] **Female advisor visibility plan** — at least one named, credited by month 3 (Concept §15 R3 is non-negotiable)
- [ ] 1Password vault with all credentials
- [ ] Sentry / RevenueCat / Superwall / TelemetryDeck dashboards configured + break-glass seat invited (Tech §13)

---

## 6. Phase 2 backlog (defer past v1)

Tracked here so they don't disappear:

- Sign in with Apple (TQ11)
- HealthKit integration — sleep + iron / ferritin reads
- watchOS companion
- Home Screen widgets (today's log + this week's photo)
- Live Activities (countdown to next photo reminder)
- iPad layout
- Android port (Concept §15 R10 — month 9–12, conditional)
- Localization (English-only at v1)
- Community / sharing (explicitly out per Concept §10 — revisit only after killing or scaling past the v1 niche)
- Custom watermarked share sheet for side-by-side comparison (Flows §08)
- Calm mode prompted proactively (TQ4)
- Snapshot tests on brand-critical surfaces (v1.2, per Tech §12)
- Promotional pricing experiments (intro offers, founder-week discount)
- Founder-credits / advisor visibility microsite

---

## 7. Change log

| Version | Date | Notes |
|---|---|---|
| v1 (draft) | 2026-05-18 | First pass. Audit of the four spec docs against a real engineering kickoff. |
