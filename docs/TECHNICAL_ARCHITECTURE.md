# Petalo — Technical Architecture

> **Audience:** iOS engineering agent and any external collaborator picking up the build.
> **Source of truth for visuals/voice:** [`BRAND_GUIDE.md`](./BRAND_GUIDE.md).
> **Source of truth for flows/screens:** [`FLOWS_AND_SCREENS.md`](./FLOWS_AND_SCREENS.md).
> **Source of truth for positioning:** [`../reference docs/PETALO_CONCEPT.md`](../reference%20docs/PETALO_CONCEPT.md).
> **Status:** v1, draft. Open items in §17.
> **Last updated:** 2026-05-17

---

## 0. How to read this doc

- This is the **tech spec**, not the build plan. It names every library, framework, and service we will use, and explains *why* each one is in.
- "Locked" decisions in this doc require founder approval to change. "Default" decisions can be revisited inside engineering as long as the contract (privacy, brand feel, App Store policy) stays intact.
- Every third-party library is itemized in §16 with version pin, license, integration mode, and the brand or business reason it's in.
- The single biggest architectural principle is in §2.3 (Local-first contract). If anything in this doc seems to violate it, this doc is wrong.

---

## 1. Stack Snapshot (one-look)

| Layer | Choice | Why (one line) |
|---|---|---|
| **Platform** | iOS 17.0+ | SwiftData maturity, App Intents, modern Charts API |
| **Language** | Swift 5.10+ | |
| **UI framework** | SwiftUI (UIKit only where SwiftUI gaps require it) | Brand mandate: Apple-Health-native (Brand §2 Mode B) |
| **Architecture pattern** | MV (Model-View) + lightweight stores via `@Observable` | SwiftUI-native; avoids MVVM ceremony |
| **Persistence** | SwiftData | Type-safe, modern, lightweight |
| **Sync** | `NSPersistentCloudKitContainer` → **user's iCloud only** | Concept §13.8; no Petalo cloud |
| **Photo storage** | On-device file store (`Application Support/Petalo/Photos/`) | Local-first; never leaves the device |
| **Camera** | AVFoundation (`AVCaptureSession`) | Native; full control over silent shutter + framing overlay |
| **Charts** | **Apple Swift Charts** (`import Charts`) | Apple-Health-aesthetic by construction |
| **Animation — illustrated** | **Lottie 4.x** (Airbnb) | Watercolor petal bloom + onboarding interstitials |
| **Animation — transitions** | **Pow** (Movingparts) | Tasteful, brand-respecting SwiftUI transitions |
| **Animation — texture** | **Inferno** (Hacking with Swift) | Metal shaders for watercolor-painted curve. Brand-defining. |
| **Haptics** | **Core Haptics** + custom AHAP patterns | Signature haptic library; named patterns |
| **Paywall UI** | **Superwall** | Remote-config paywall + A/B (Concept §7 mandates A/B) |
| **Subscriptions** | **RevenueCat** (wraps StoreKit 2) | Server-side validation, restore, refund webhooks |
| **Crash + perf** | **Sentry** (`sentry-cocoa`) | Crashes, perf transactions, breadcrumbs |
| **Product analytics** | **TelemetryDeck** | Privacy-first, Swift-native, matches brand |
| **Notifications** | `UserNotifications` (local only at v1) | No remote push required at launch |
| **Permissions** | AVFoundation (camera), `UNUserNotificationCenter` (push) — **no** Photo Library | Local-first; we never read existing photos |
| **Dep mgmt** | **Swift Package Manager** | Native; zero CocoaPods |
| **Lint / format** | **SwiftLint** + **swift-format** | |
| **Dev hot-reload** | **Inject** (Krzysztof Zabłocki) | Iteration speed on view code |
| **Type-safe defaults** | **Defaults** (Sindre Sorhus) | Replaces raw `UserDefaults` |
| **Type-safe assets/colors** | **SwiftGen** | Generates `Asset.Colors.bloomCream` etc. |
| **Logging** | `os.Logger` | Structured Apple logging |
| **Testing** | Swift Testing (iOS 18+ host) + ViewInspector | |
| **CI/CD** | **Xcode Cloud** | Native; covers v1 build volume |

**Total third-party dependencies at launch: 10.** (See §16 for the full enumerated list.) That's deliberately low for an indie app and well under our internal ceiling of 15.

---

## 2. Platform & application architecture

### 2.1 Targets
- **Minimum deployment target:** iOS 17.0. Locked.
  - Rationale: SwiftData is materially better at iOS 17, App Intents are stable, modern Swift Charts API is available. The user demographic (Concept §3: US women 25–40) skews high on device freshness.
- **Idioms supported:** iPhone (portrait primary, landscape on `S-CMP-02` photo comparison only).
- **iPad / Mac Catalyst:** Out of scope v1. Layout must not break at iPad sizes — use `@Environment(\.horizontalSizeClass)`, no fixed widths.
- **watchOS / widgets / Live Activities / App Intents:** Out of scope v1. Backlog for v1.1.

### 2.2 App architecture pattern
- **Pattern:** SwiftUI **MV** (Model–View) with `@Observable` stores. No formal MVVM, no Coordinator. Each tab gets a single root view and a single `@Observable` store; child views read state via `@Bindable` and pass actions up via closures.
- **Why not MVVM?** The boilerplate doesn't earn its keep at this scope. We have three tabs, ~38 screens, no networking layer. `@Observable` (iOS 17) collapses the VM into the model itself.
- **Folder layout** (mirrors `FLOWS_AND_SCREENS.md` IDs so QA and design vocabularies match):

```
Petalo/
  App/
    PetaloApp.swift
    AppRouter.swift              # Splash → Onboarding | Paywall | TabRoot
    Theme/                       # Brand tokens (Quiet/Bloom), Type, Motion
  Features/
    Onboarding/                  # F-ONB (S-OB-01 … S-OB-13)
    Paywall/                     # F-PAY  (S-PAY-01 … S-PAY-04)
    Today/                       # F-TD   (S-TD-01)
    DailyLog/                    # F-LOG  (S-LOG-01, S-LOG-02)
    PhotoCapture/                # F-PHOTO (S-PH-01 … S-PH-05)
    Timeline/                    # F-TL   (S-TL-01 … S-TL-05)
    Compare/                     # F-COMPARE (S-CMP-01, S-CMP-02)
    Milestone/                   # F-MILESTONE (S-MS-01, S-MS-02)
    Learn/                       # F-EDU  (S-LRN-01 … S-LRN-03)
    Settings/                    # F-SETTINGS (S-SET-01, S-SET-02)
  Core/
    Persistence/                 # SwiftData container, CloudKit setup
    Photos/                      # PhotoStore (local file API)
    Haptics/                     # HapticEngine + AHAP loader
    Subscription/                # RevenueCat + Superwall facades
    Notifications/               # UNUserNotificationCenter wrapper
    Analytics/                   # TelemetryDeck + Sentry facade
    Health/                      # (Phase 2) HealthKit facade
    Routing/                     # Deep-link + screen ID registry
  Domain/
    Models/                      # SwiftData @Model types
    Personalization/             # Recovery-curve heuristic
  Resources/
    Lottie/                      # *.json
    Haptics/                     # *.ahap
    Shaders/                     # *.metal
    Localizable.xcstrings        # iOS 17 string catalog
  Tests/
```

### 2.3 Local-first contract (load-bearing)
- All user data — photos, daily logs, weekly photo metadata, personalization quiz answers, notes — **must persist locally first** via SwiftData + the on-device file store. Network is never the source of truth.
- **iCloud sync is opt-in** via `NSPersistentCloudKitContainer` writing to the user's private CloudKit DB. Petalo never holds a key, never operates a server-side store.
- Petalo has **no backend server at v1.** Every third-party SDK in this doc is either device-side or owns its own server (RevenueCat, Superwall, Sentry, TelemetryDeck).
- Photo files are written with `Data.WritingOptions.completeFileProtectionUntilFirstUserAuthentication` and stored in `Application Support/Petalo/Photos/`.

If a third-party SDK would require us to upload a user photo, **do not integrate it.** This is a brand-and-business decision (Concept §15 R8), not a tech preference.

---

## 3. Data layer

### 3.1 SwiftData models (v1)
- `UserProfile` — singleton. `weeksPostpartumAtSignup`, `signupDate`, `factors: [Factor]`, `hairTexture`, `hairDensity`, `calmModeEnabled`, `preferredPhotoAngles`.
- `ShedLog` — daily. `date`, `value (1...5)`, `sleep?`, `stress?`, `mood?`.
- `PhotoAsset` — weekly. `week`, `angle`, `captureDate`, `fileURL` (relative), `note?`.
- `Milestone` — unlocked moments. `id`, `unlockedAt?`, `viewedAt?`, `comparedFromMilestone: Bool`.
- `PaywallSession` — one row per paywall presentation, for A/B analysis. `presentedAt`, `position (postQuiz | postFirstPhoto)`, `variant`, `outcome`.

### 3.2 Sync model
- SwiftData container backed by `ModelConfiguration(cloudKitDatabase: .private("iCloud.com.petalo.app"))`.
- A single Settings toggle (`SyncSettings.iCloudSyncEnabled`) drives whether the container is created with `.private` or `.none`. Toggling at runtime re-creates the container with a one-screen "we're moving your data" notice — never silently.

### 3.3 Photo store
- **Storage:** `PhotoAsset` carries an `imageData: Data` field marked `@Attribute(.externalStorage)`. SwiftData transparently writes the bytes to disk under the app container (so the SwiftData model stays small) AND, when iCloud sync is enabled, replicates them via CloudKit as `CKAsset`. **Critical:** this means turning iCloud sync on after photos already exist will automatically replicate them — no migration code needed. See §16 for the full lifecycle story.
- **API surface:** `protocol PhotoStore { func save(_:capturedAt:angle:week:) -> PhotoAsset; func load(_ asset: PhotoAsset) -> UIImage?; func delete(_:); func totalBytes() -> Int64; }`. The protocol hides the SwiftData detail from `Features/`.
- JPEG quality **0.92**. Re-encoding strategy: never re-encode. We store exactly what the camera produced.
- Image cache: in-memory `NSCache<NSUUID, UIImage>` keyed by `PhotoAsset.id`. No separate disk cache — SwiftData's external-storage file is the disk cache.

---

## 4. Charts & data visualization

### 4.1 Framework
- **Apple Swift Charts** (`import Charts`). Locked.
- Why: Brand §12 + Concept §5 explicitly call for the Apple-Health visual aesthetic. Swift Charts produces that aesthetic for free.

### 4.2 Chart contracts (mirrors Brand §12)
- One line + one area-fill per chart by default.
- Line: `Quiet/Accent` (`#C58A85`), 2pt stroke.
- Area: `Quiet/SageSoft` (`#C8D3BF`) at 60% opacity.
- X-axis: **weekly or monthly aggregation only.** Never daily (Concept §15 R7 — anxiety amplification).
- Y-axis: unitless or relative ("vs. your week 1"). Avoid raw counts.
- Calm mode (Settings toggle) hides all numeric labels — the chart renders as a shape only.

### 4.3 The recovery-curve "watercolor" treatment (brand-defining)
Default Swift Charts produces a sharp `AreaMark`. To match the watercolor brand aesthetic, the area-fill under the recovery curve is rendered through a custom **Metal shader (`watercolor.metal`) via Inferno**, applied as a SwiftUI `colorEffect`. The shader applies subtle grain, edge softness, and a faint pigment-pooling effect at the boundary. This is the single most "us" visual element in the app.

- The shader is gated behind `if !ReduceTransparency && supportsMetal` for accessibility and old-hardware fallbacks.
- If unavailable, fall back to a static `Quiet/SageSoft` area-fill — graceful, never broken.

### 4.4 HealthKit (Phase 2, deferred)
- **Not in v1.** v1 ships without any HealthKit entitlement.
- Phase 2 path: read-only HealthKit access for sleep, mindful minutes, and (where available) iron / ferritin from labs synced to Health. Surfaced as optional context next to the shed log.
- Adding HealthKit later requires App Store review re-approval but does not break local-first.

---

## 5. Animation system

We compose three animation tools, each with a different job, to produce a feel no off-the-shelf SwiftUI app can match. **None of them are general-purpose decoration — each has a specific brand-mapped role (see Brand §9).**

### 5.1 Lottie (illustrated)
- Used for hand-drawn watercolor animations exported from After Effects.
- **In-app uses:** the splash petal fade-in (`S-LCH-01`), the "building your timeline" interstitial (`S-OB-08`), the milestone bloom (`S-MS-01`), the empty-state petals.
- **Performance:** all Lottie files ≤ 200KB; force `renderingEngine = .coreAnimation` (not Metal) to keep splash sub-800ms.
- **Reduce Motion:** every Lottie animation has a 1-frame poster fallback. When `UIAccessibility.isReduceMotionEnabled` is true, render the poster.

### 5.2 Pow (transitions)
- Used for SwiftUI `.transition()` and `.changeEffect()` moments that should feel tactile, not generic.
- **In-app uses (limited, by design):**
  - `S-PAY-01` paywall hero — Pow `.movingParts.poof` is NOT used (too playful). Instead, `.movingParts.snapshot` on the Quiet plan card so it lifts in with weight.
  - `S-MS-01` milestone reveal title — `.changeEffect(.glow(color: Bloom/Gold))`.
  - Daily log card lift on submit — `.changeEffect(.shimmer)` once, gold-tinted.
- **What we do NOT use Pow for:** confetti (`.confetti`), anvil, vapor, rays, or any "fun" presets. They violate the brand (Brand §3 anti-personality).

### 5.3 Inferno (Metal shader effects)
- Used for two specific surfaces:
  1. **Watercolor area fill** under the recovery curve (see §4.3).
  2. **Petal mark wash** on the app icon's launch-screen variant — gives the petal a subtle pigment-bloom when the app opens.
- Anywhere else, default to native SwiftUI. Shaders are expensive and we are not building a game.

### 5.4 Native SwiftUI motion (the workhorse)
- `withAnimation(.easeInOut(duration: 0.32))` is the default for all card lifts, tab switches, sheet presentations.
- **Spring is used in exactly one place:** the side-by-side photo scrub (`S-CMP-02`), `interpolatingSpring(stiffness: 90, damping: 12)`. Brand §9.2 — *the one place we use a spring*.

### 5.5 Animation budget
- Every screen has a hard motion budget: **≤ 2 animated elements at any moment.** A milestone with a Lottie bloom + a Pow glow effect = 2. Adding a Pow shimmer on top = 3 = rejected.
- `Reduce Motion` collapses everything to a 120ms cross-fade. Tested on every screen.

---

## 6. Haptics — the signature library

> Concept §5 + Brand §10 limit *how often* we use haptics. This section governs *what* they feel like when we do. The goal: a haptic palette that is recognizably Petalo within three taps.

### 6.1 Foundation
- **Core Haptics** directly via `CHHapticEngine` and `.ahap` pattern files. Locked.
- No third-party haptic library — they all wrap `UIImpactFeedbackGenerator`, which is generic. We are not using the generic presets except as a fallback when Core Haptics is unavailable.
- A single `HapticEngine` singleton (in `Core/Haptics/`) owns the engine, restart logic, and AHAP catalog.

### 6.2 Signature pattern library (AHAP files, custom-authored)
Each is a named, brand-owned haptic. Engineering treats these like brand tokens.

| Pattern file | Feel | Used on |
|---|---|---|
| `petal_tap.ahap` | A single soft transient (intensity 0.45, sharpness 0.30) | **Every primary button in onboarding.** The "Petalo tap." |
| `petal_tap_secondary.ahap` | Even softer (intensity 0.30, sharpness 0.25) | Onboarding secondary actions, chip selections |
| `petal_bloom.ahap` | A slow rise — continuous haptic ramping 0.0 → 0.7 intensity over 600ms, capped by a single transient | Milestone reveal (`S-MS-01`); paywall trial start (`S-PAY-02`) |
| `shed_tick.ahap` | A short, dry click (intensity 0.35, sharpness 0.85) | The 5-tile shed scale picker (`S-LOG-01`) — once per tile |
| `photo_capture.ahap` | A soft transient + a 200ms continuous wash that fades | Photo shutter (`S-PH-02`). Replaces the silent shutter's missing acoustic feedback. |
| `weekly_unlock.ahap` | Two slow transients spaced 180ms apart, gold-warm | First photo of a new week — fires once |
| `gentle_complete.ahap` | One soft transient | Daily log save (`S-LOG-01` finish) |

### 6.3 Onboarding haptic protocol (explicit per user request)
Onboarding is the densest haptic surface. Heavier than the rest of the app on purpose — this is where we earn the "feels different" reaction in the first 90 seconds.

| Screen | Action | Haptic |
|---|---|---|
| `S-OB-01` Welcome | "Begin" tap | `petal_tap` |
| `S-OB-02` Reassurance | "Show me my timeline" tap | `petal_tap` |
| `S-OB-03` Weeks postpartum | Wheel value change | `.selection` (system, very light) |
| `S-OB-03` | "Continue" tap | `petal_tap` |
| `S-OB-04` Factors | Chip toggle | `petal_tap_secondary` per chip |
| `S-OB-04` | "Continue" tap | `petal_tap` |
| `S-OB-05` Hair type | Selection | `petal_tap_secondary` |
| `S-OB-06` Baseline | Scale tile selection | `shed_tick` |
| `S-OB-07` PPD check | "I'm doing okay" | `petal_tap` |
| `S-OB-08` Interstitial | Auto-advance | none (don't haptic on a non-user event) |
| `S-OB-09` Timeline reveal | Reveal moment + CTA tap | `petal_bloom` on reveal, `petal_tap` on CTA |
| `S-OB-10` Photo intro | "Take my first photo" | `petal_tap` |
| `S-OB-12` Capture | Shutter | `photo_capture` |
| `S-OB-13` Confirmation | Auto-enter | `gentle_complete` |
| `S-PAY-01` Paywall | Plan card selection | `petal_tap_secondary` |
| `S-PAY-01` | "Start free trial" | `petal_tap` |
| `S-PAY-02` Trial start | Reveal | `petal_bloom` |

### 6.4 Hard rules
- No `.error` or `.warning` system haptics anywhere. Ever. (Brand §10.)
- Never haptic on a non-user event (system notification, timer, auto-advance). One exception: paywall-trial-start reveal because the user just chose to be there.
- All haptics gated through `HapticEngine.fire(.petalTap)` so we can globally disable them (Settings → Display → "Reduce haptics") and so a future audit is one file.
- Engine lifecycle: start lazy on first use, restart on `CHHapticEngine.stoppedHandler`, idle after 4 seconds. Battery cost is negligible.

### 6.5 Fallbacks
- If `CHHapticEngine.capabilitiesForHardware().supportsHaptics == false`, fall back to `UIImpactFeedbackGenerator(style: .soft)` for `petal_tap` and `.selection` for `petal_tap_secondary`. The signature is lost but nothing breaks.

---

## 7. Subscriptions & paywall

### 7.1 The split
This is intentional and worth understanding clearly:

- **Superwall** owns the **paywall presentation layer** — what the user sees, A/B variants, copy/image swaps without an App Store release, paywall triggers, and the post-purchase confirmation screen routing.
- **RevenueCat** owns the **subscription state layer** — StoreKit 2 wrapping, entitlement state (`hasActiveEntitlement: Bool`), restore, refund handling, server-side validation, webhooks for downstream tooling.
- **Apple StoreKit 2** is the transport — neither SDK calls Apple directly without going through this layer.

The two SDKs interoperate cleanly: Superwall reads RevenueCat for entitlement state; RevenueCat reads Superwall's purchase events. **This is a documented Superwall + RevenueCat integration**, not a hack.

### 7.2 Product catalog (draft IDs)
| Plan | StoreKit ID | RevenueCat package | Display |
|---|---|---|---|
| Annual + 3-day trial | `petalo.annual.v1` | `petalo_annual` (offering: `default`) | $79/yr |
| Monthly | `petalo.monthly.v1` | `petalo_monthly` | $14.99/mo |
| Weekly | `petalo.weekly.v1` | `petalo_weekly` | $4.99/wk |

Single RevenueCat entitlement: `petalo_pro`. The app reads only `customerInfo.entitlements.active["petalo_pro"] != nil`.

### 7.3 Paywall placements (Superwall triggers)
- `paywall_post_first_photo` — fires from `S-OB-13` confirmation (v1 default).
- `paywall_post_quiz` — fires from `S-OB-09` timeline reveal (A/B variant per Concept §7).
- `paywall_softkill_relaunch` — fires from `S-PAY-04` re-launch.
- `paywall_resubscribe` — fires from Settings → Subscription → "Resubscribe".

Each trigger reads its variant from Superwall remote config so the founder can re-test copy and visuals without shipping.

### 7.4 Entitlement source-of-truth
- Single accessor: `SubscriptionService.shared.hasActiveEntitlement: AnyPublisher<Bool, Never>`.
- App router (`AppRouter`) subscribes; when it flips to false, routes to `S-PAY-04` on next cold launch only (per Brand: no mid-session interception).
- All SwiftUI views reading entitlement do so through `@Environment(\.hasActiveEntitlement)` — easy to mock in previews and tests.

### 7.5 Webhooks (future-proofing)
RevenueCat is configured with a webhook endpoint placeholder so that — when we eventually want refund-rate alerting, MRR tracking outside Apple's dashboards, or a Slack drop on every new sub — we can flip it on without re-shipping. **No webhook is consumed by Petalo's own infrastructure at v1** because we have no server.

---

## 8. Monitoring, crashes & analytics

### 8.1 Sentry — crashes + perf
- SDK: `sentry-cocoa`.
- DSN held in `.xcconfig` so it is not committed.
- Sample rate: `tracesSampleRate = 0.10` for performance, `100%` for crashes.
- **Breadcrumb hygiene:** breadcrumbs may name screen IDs (`S-PH-02 opened`) but **must never** contain photo metadata, user names, or any quiz answers (Brand §15).
- `beforeSend` hook strips: any string matching `/wk\d+-/` (photo filename), `mailto:`, `iCloud.*`.
- User identifier: a one-way hash of the install UUID (no Apple ID, no IDFA, no email).

### 8.2 TelemetryDeck — product analytics
- Privacy-first: events aggregate on the device before they're sent; **no per-user timelines on the server.** This matches Concept §13.8 / Brand §15.
- App ID lives in `.xcconfig`.
- One-way hashed signal identifier (same as Sentry).
- Event taxonomy is defined in a single Swift enum (`AnalyticsEvent`) so we can audit it in one file. The enum cases mirror the telemetry names already specified in `FLOWS_AND_SCREENS.md` (`paywall_viewed`, `photo_captured`, `milestone_unlocked`, etc.).

### 8.3 What we explicitly do not collect
- Photo content. Photo dimensions. Photo capture environment.
- Quiz answer values (we only collect that the quiz was completed).
- Subscriber email or Apple ID.
- Approximate location.

### 8.4 Logging
- `os.Logger` with subsystem `app.petalo` and per-feature categories (`onboarding`, `photo`, `subscription`, etc.).
- Logs are local-only; they are not shipped to Sentry or TelemetryDeck.

---

## 9. Notifications

- **v1 ships local notifications only.** `UNUserNotificationCenter.requestAuthorization(options: [.alert, .sound])` — note: not `.badge` (Brand §16).
- Notification content matches the copy library in `FLOWS_AND_SCREENS.md` §14, verbatim.
- Scheduling logic in `NotificationScheduler`:
  - `n_photo_weekly` rescheduled every time `S-TD-01` opens, based on Settings.
  - Quiet hours (22:00–07:00 local) enforced by adjusting `UNCalendarNotificationTrigger.dateMatching`.
  - 4-hour suppression after any in-app session: `lastSessionEndedAt` written on `scenePhase == .background`; before scheduling, push date is `max(scheduledDate, lastSessionEndedAt + 4h)`.
- **No remote push at v1.** No APNs entitlement. No third-party push SDK. Adding it later (e.g., for marketing notifications) is a Phase 2 decision and would require a privacy-policy update.

---

## 10. Permissions

| Permission | Requested when | Required? | Rationale |
|---|---|---|---|
| Camera (`AVAuthorizationStatus`) | `S-OB-11` first, in-context per photo capture after | No — first-photo skippable | Required for the retention surface but never blocks core navigation |
| Notifications | After `S-PAY-02` (post-trial-start), not in onboarding | No | Brand §16 — soft, low-frequency |
| Photo Library | **Never** | n/a | We never read existing photos. This is a brand commitment, not an oversight. |
| HealthKit | **Not in v1** | n/a | Phase 2 |
| Microphone | Never | n/a | We don't capture video or audio |
| Location | Never | n/a | We don't use it |

Each permission request is wrapped by an in-app **rationale screen** before the system prompt — so users land on the system dialog already knowing what we're asking and why.

---

## 11. Code quality, formatting, tooling

| Tool | Role | Config |
|---|---|---|
| **SwiftLint** | Static analysis | `.swiftlint.yml` extending Airbnb's, plus custom rule banning `print(`, banning `UIImpactFeedbackGenerator` outside `Core/Haptics/`, banning `Color.red`/`Color.blue` outside `Theme/` (Brand §4.5 — no pure red, no pure blue) |
| **swift-format** | Formatting | Apple's tool; run via pre-commit + Xcode build phase |
| **SwiftGen** | Code-gen for assets, colors, strings, fonts | Outputs `Asset.Colors.bloomCream`, `Asset.Strings.Onboarding.welcomeTitle` |
| **Inject** (Krzysztof Zabłocki) | Hot-reload for SwiftUI in DEBUG | Wrap every screen's root view in `.enableInjection()` |
| **Periphery** | Dead-code detection | Run on CI weekly |
| **xcbeautify** | Pretty xcodebuild output | CI |

---

### 11.1 Content production tools (not bundled with the app)

The illustration and animation pipeline lives outside the app binary but is engineering's responsibility to wire into the project (file naming, Lottie JSON imports, asset catalog placement). See Brand Guide §7.4 for the full methodology.

| Tool | Role | Plan / cost |
|---|---|---|
| **Midjourney** | Primary watercolor illustration generator. Source for: onboarding heroes, education modules, milestones, marketing carousels. | Standard $30/mo (Pro $60/mo if volume grows). |
| **Adobe Firefly** | App Store creative specifically — commercially-trained dataset = cleaner IP posture for the assets Apple scrutinizes most. | Included with Adobe CC. |
| **Photoshop** | Polish + palette correction on every Midjourney output before it lands in the asset catalog. | Adobe CC. |
| **After Effects + Bodymovin** | Lottie animation export pipeline. Animates Midjourney stills into the ~5 Lottie compositions Petalo needs. | Adobe CC ($25/mo). |
| **LottieFiles** | In-browser Lottie validation, file-size profiling against the ≤ 200KB budget (Tech §5.1). | Free at our scope. |
| **Runway / Luma / Kling** | Optional video-AI for animating a still when AE keyframing isn't worth the time; convert MP4 to Lottie via frame extraction. | Pay-as-you-go, ~$0–15 per asset. |
| **Recraft** | Optional vector AI. Reserved for the few precision-vector pieces (photo capture angle silhouettes); never primary. | Free tier or $12/mo. |

**Hard rule that crosses into engineering:** the petal mark is hand-locked, not AI-generated (Brand §7.4 Rule 1). Any PR adding a new app-icon variant, splash variant, or section-divider mark must use the canonical petal asset from `/Resources/PetalMark/`. Do not regenerate.

---

## 12. Testing

- **Swift Testing** (`import Testing`) — primary unit + integration framework. iOS 18+ runner, can target iOS 17 builds.
- **ViewInspector** — SwiftUI view assertions in unit tests.
- **XCUITest** — minimal coverage: onboarding happy path, paywall presentation, photo capture happy path, restore purchase.
- **Snapshot tests:** **deliberately not used at v1.** Snapshot tests on brand-critical surfaces (paywall, milestone reveal) are valuable but high-maintenance; revisit in v1.2.
- Coverage target: 60% on `Core/`, 80% on `Domain/`, no target on `Features/` (UI). Don't measure `Features/`.

---

## 13. Dependency management & supply chain

- **Swift Package Manager only.** No CocoaPods, no Carthage.
- Every dependency pinned to an **exact minor version** in `Package.resolved`; major upgrades are a deliberate ticket.
- Sentry, RevenueCat, Superwall, TelemetryDeck dashboards each have **two seats**: founder + a break-glass seat (1Password vault).
- Apple Developer account has 2FA + a hardware key. App Store Connect API key stored in 1Password.
- All SDKs reviewed for: privacy manifest compliance (Apple's `PrivacyInfo.xcprivacy` requirement as of May 2024), App Tracking Transparency exposure (Petalo does not request ATT — none of our SDKs depend on it), and a clean App Store review history.

---

## 14. Build, release & CI/CD

- **Xcode Cloud** for CI at v1.
  - Workflows: `PR` (build + test on push), `Beta` (TestFlight on push to `main`), `Release` (App Store submit on git tag `v*`).
  - Beta secrets injected via `.xcconfig` files filled from Xcode Cloud's environment variables.
- **Branching:** `main` is always shippable. Feature work on `feat/*`. Hotfixes on `hotfix/*` cut from a release tag.
- **Versioning:** Semantic, marketing version `MAJOR.MINOR.PATCH`. Build number auto-incremented by Xcode Cloud (`CI_BUILD_NUMBER`).
- **Privacy manifest:** committed at `Petalo/Petalo/PrivacyInfo.xcprivacy`; lists `NSPrivacyAccessedAPICategoryUserDefaults`, `NSPrivacyAccessedAPICategoryFileTimestamp`, `NSPrivacyAccessedAPICategorySystemBootTime` (Sentry needs the last one).

---

## 15. Privacy & data-flow diagram

The mental model every engineer should hold:

```
            ┌─────────────────────────────────────────────┐
            │                  Device                     │
            │                                             │
   user ──► │  Petalo app                                 │
            │   ├── SwiftData ──────┐                     │
            │   ├── Photo file store│                     │
            │   ├── HapticEngine    │                     │
            │   └── Notifications   │                     │
            │                       │                     │
            │                       ▼                     │
            │              iCloud (USER's)                │
            │              private CloudKit DB            │
            │              (opt-in toggle)                │
            └─────────────┬─────────────┬─────────┬───────┘
                          │             │         │
                  no photo, no PII metadata, just events / crashes
                          │             │         │
                          ▼             ▼         ▼
                     RevenueCat    Superwall   Sentry + TelemetryDeck
                     (entitlement) (paywall)   (crashes + events)
```

**Three things never leave the device:**
1. Photos.
2. Quiz answer values (we only log "quiz completed").
3. Daily log values, notes, milestone history.

---

## 16. Identity, storage & lifecycle

This section unifies what each layer holds, what identity Petalo uses, and what happens at every lifecycle event a user can hit. It is the answer to *"Is login required? What happens if she deletes the app? What happens on a new phone?"*

### 16.1 No Petalo account — by design

Petalo does not have its own login. **No email, no password, no Sign in with Apple at v1.** Identity is implicit and rides on Apple's primitives:

| Concern | Carrier |
|---|---|
| Who the user is on a device | The iOS install — one install = one user |
| Subscription state | The signed-in **Apple ID** (StoreKit 2) |
| Cross-device data portability | The signed-in **iCloud account** (CloudKit private DB), opt-in |
| Anonymous telemetry ID | A one-way hash of the install UUID (regenerated on reinstall) |

**Why no login screen?** Onboarding is already 13 screens (Flows §04). Adding account creation on top is a measurable conversion killer. Apple's primitives cover everything we need.

**Why no Sign in with Apple at v1?** Considered. Rejected because:
- StoreKit 2's `Transaction.currentEntitlements` already detects an active subscription on a new device with the same Apple ID — silent restore happens before the user sees the paywall.
- iCloud sync (opt-in, see §16.6) covers data portability when the same Apple ID is used.
- A SIWA step changes the brand feel from "calm onboarding" to "create an account." Bad trade for a non-social, single-user app.
- See TQ11 in §18 — to be revisited at v1.1 if cross-device restore friction shows up in support requests.

### 16.2 The three storage tiers

```
┌──────────────────────────────────────────────────────────────────┐
│ Tier 1 — Device-local (always on)                                │
│                                                                  │
│   ├─ SwiftData store (this device only)                          │
│   │   ├─ UserProfile     (quiz answers)                          │
│   │   ├─ ShedLog         (every daily log)                       │
│   │   ├─ PhotoAsset      (week, angle, date, note, image bytes)  │
│   │   ├─ Milestone                                               │
│   │   └─ PaywallSession                                          │
│   ├─ Photo bytes — on disk via @Attribute(.externalStorage)      │
│   ├─ UserDefaults (preferences only, via `Defaults` library)     │
│   └─ Scheduled local pushes (UNUserNotificationCenter)           │
└──────────────────────────────────────────────────────────────────┘
                              ↕  (opt-in sync)
┌──────────────────────────────────────────────────────────────────┐
│ Tier 2 — User's iCloud (opt-in toggle)                           │
│                                                                  │
│   └─ SwiftData replicated to her **private** CloudKit DB         │
│      Photo bytes replicated as CKAsset (via @externalStorage)    │
│      NOT iCloud Drive. Invisible in the Files app.               │
└──────────────────────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────────────────────┐
│ Tier 3 — Apple ID (system-managed, always on)                    │
│                                                                  │
│   └─ Subscription entitlement, read by StoreKit 2 + RevenueCat   │
└──────────────────────────────────────────────────────────────────┘
```

**Petalo operates no server.** RevenueCat, Superwall, Sentry, and TelemetryDeck each run their own infrastructure — but each receives only what the device explicitly sends, and **none of them ever sees a photo, a log value, a quiz answer, or a note.** This is the local-first contract from §2.3 made concrete.

### 16.3 Lifecycle events — the complete table

| Event | What Petalo does | What the user keeps |
|---|---|---|
| **First install** | Splash → Onboarding. Generates install UUID. Asks for camera permission inline (Permissions §10). | n/a |
| **Cold launch, no entitlement** | Routes to `S-PAY-04` soft-kill (Flows §03 + §05). | Existing local data preserved silently. |
| **Cold launch, entitlement active** | Routes to Today (`S-TD-01`). | All local data + iCloud-resident data (if sync was on). |
| **User deletes the app** | iOS purges the entire app container — SwiftData, photo bytes, defaults, scheduled pushes. | **If iCloud sync was on:** everything is preserved in her private CloudKit DB and restored on reinstall + same iCloud. **If sync was off:** all local data is gone. **Subscription is preserved on the Apple ID** regardless. |
| **Reinstall, same device, same iCloud** | Cold launch → splash. StoreKit 2 silently restores entitlement before any paywall would show. If sync was on, CloudKit repopulates over ~30s with a Quiet skeleton banner: *"Restoring from your iCloud…"* If sync was off, onboarding starts fresh. | Subscription always. Everything else iff sync was on. |
| **New device, same Apple ID + same iCloud** | Identical to the reinstall path. | Subscription + everything iff sync was on. |
| **New device, same Apple ID, different iCloud** | Treated as a brand-new user for data. Subscription auto-restores. Onboarding repeats. Photos cannot be migrated — they live in the previous iCloud. | Subscription only. |
| **Subscription lapses** | RevenueCat entitlement flips false on the next entitlement check. Current session unaffected. Next cold launch routes to `S-PAY-04`. | All local + iCloud data preserved indefinitely. |
| **Subscription refunded** | Identical to lapse. StoreKit transaction event fires; entitlement flips false. | Same. |
| **User toggles iCloud sync OFF** | Container re-created with no CloudKit option. Local data preserved. **CloudKit copy is left in place** (we do not auto-purge it). One-screen explainer shown during the toggle. | Local data. CloudKit-resident copy still exists if she ever flips the toggle back on. |
| **User toggles iCloud sync ON** | Container re-created with `.private("iCloud.com.petalo.app")`. Existing local SwiftData + photo bytes are pushed to CloudKit over the next few minutes. | Everything. |
| **User signs out of iCloud at the system level** | SwiftData stops syncing silently. We show a one-time Quiet banner in Today: *"iCloud sync paused — sign in to keep your timeline backed up."* No local data lost. | Local data. CloudKit sync resumes when she signs back in. |
| **User runs F-DELETE** | Two-step confirmation. Wipes SwiftData store + photo bytes + CloudKit private zone (if sync is on). Re-launches into onboarding. **Subscription is NOT cancelled** — copy says so explicitly with a deep link to manage. | Subscription only (unless she separately cancels). |
| **Family Sharing** | Enabled at the StoreKit product level for all three plans. RevenueCat surfaces the entitlement to family members natively. | Each family member gets her own private CloudKit DB — they share only the entitlement, not the data. |
| **iCloud storage full** | CloudKit operations fail silently in the background. We surface a one-time Quiet sheet *"Your iCloud is full — your photos aren't syncing right now."* with a link to system Manage Storage. | Local data, always. |
| **Time-traveling system clock** | SwiftData uses dates as natural keys. Acceptable risk — iOS makes this hard to do accidentally. | n/a |

### 16.4 Minimum she has to do

To go from cold install to a fully working, cross-device, restoreable Petalo:

1. Install + complete onboarding.
2. Subscribe.
3. *(Optional but recommended)* Turn on iCloud sync from the prompt on second launch.

That's it. No account creation. No email entered. No password. No SIWA.

### 16.5 The iCloud sync opt-in moment

Per TQ8: default is **opt-in, prompted once on second launch.**

**Why not first launch?** She's already in flow (onboarding → paywall → first day). Adding a sync prompt at that moment is too much.

**Why not silently default on?** Privacy purists rightly object — iCloud is the user's storage, not ours to claim. Asking explicitly is the brand-aligned move (Brand §15 — privacy as a surface).

**Why second launch specifically?** By then she has at least one photo, so the prompt reads as protective, not bureaucratic.

The prompt copy:
> **Keep your timeline safe.**
>
> Turn on iCloud sync to keep your photos and timeline if you ever change phones or reinstall Petalo. Your photos stay in *your* iCloud — we never see them.
>
> **[ Turn on iCloud sync ]**   **Maybe later**

If declined, the prompt never re-appears as a popup. It lives permanently in Settings → Privacy & data as a sage-toned card: *"iCloud sync is off. Your photos live only on this iPhone."*

### 16.6 Subscription–identity edge cases

- **Family Sharing collisions** — RevenueCat handles this. If user A has the subscription and shares it with family member B, B gets the `petalo_pro` entitlement but **does not share A's data.** B's onboarding is independent; B's photos live in B's iCloud.
- **Two Apple IDs on one device** (App Store ID ≠ iCloud ID) — uncommon but possible. We document this behavior in Settings → Privacy & data: subscription follows the App Store ID; data follows the iCloud ID.
- **Subscription transferred** (e.g., user switches Apple ID entirely) — old data is orphaned in the old iCloud. We surface a one-time message in Settings if RevenueCat detects an `appUserID` change.

### 16.7 What is explicitly out of scope (v1)

- ❌ Petalo account / email login.
- ❌ Sign in with Apple. (TQ11 — reconsider at v1.1.)
- ❌ Password-protected app launch. (iOS Screen Time / Face ID for hidden apps handles this if the user wants it.)
- ❌ Multi-user-per-device. One install = one user. (Family Sharing handles the multi-user-per-family case.)
- ❌ Web access. There is no web app. There is no *"log in at petaloapp.io and see your timeline."* Local-first means local-only.
- ❌ Export-to-Petalo's-servers. Export-to-PDF for the user's own files (`S-TL-05`) is in scope; export to anything we control is not, because we control nothing.

---

## 17. Library inventory (the complete list)

Pin versions chosen at the time of writing — confirm latest stable at install.

| # | Library | Version (pin) | License | Integration | What it does | Brand / business reason |
|---|---|---|---|---|---|---|
| 1 | **Lottie** | `4.5.x` | Apache-2.0 | SPM | Render AE-exported watercolor animations | Brand §7 — the watercolor language only works if it animates softly |
| 2 | **Pow** | `1.x` | MIT | SPM | Tasteful SwiftUI transitions / change effects | Brand §9 — selectively, never confetti |
| 3 | **Inferno** | `latest` (Hacking with Swift) | MIT | SPM | Metal shader effects | Brand-defining: watercolor area-fill under the recovery curve |
| 4 | **Superwall** (`SuperwallKit`) | `3.x` | MIT | SPM | Paywall UI + remote config + A/B | Concept §7 mandates paywall position A/B |
| 5 | **RevenueCat** (`RevenueCat`) | `5.x` | MIT | SPM | Subscription wrapper around StoreKit 2 | Server-side validation, restore, refund webhooks |
| 6 | **Sentry** (`sentry-cocoa`) | `8.x` | MIT | SPM | Crash + perf monitoring | Founder mandate |
| 7 | **TelemetryDeck** (`TelemetryDeck-Swift`) | `2.x` | MIT | SPM | Privacy-first product analytics | Matches Brand §15 privacy commitment |
| 8 | **Defaults** (Sindre Sorhus) | `8.x` | MIT | SPM | Type-safe `UserDefaults` | Removes a class of bugs |
| 9 | **Inject** (Krzysztof Zabłocki) | `1.x` | MIT | SPM (DEBUG only) | Hot reload | Engineering speed |
| 10 | **ViewInspector** | `0.10.x` | MIT | SPM (TEST only) | SwiftUI test inspection | Testing |

**Apple-supplied frameworks** (not in the inventory above because they ship with iOS): SwiftUI, SwiftData, CloudKit, AVFoundation, Charts (Swift Charts), Core Haptics, UserNotifications, StoreKit 2, OSLog, MetalKit (via Inferno), Combine.

**Tooling** (not bundled with the app binary): SwiftLint, swift-format, SwiftGen, Periphery, xcbeautify.

---

## 18. Open questions (for the engineering agent + founder)

| # | Question | Owner | Notes |
|---|---|---|---|
| TQ1 | Lock iOS 17.0 vs. iOS 18.0 minimum? | Founder | iOS 18 enables Swift Testing on-device, Live Activities. Locking 17 is the safer market call. |
| TQ2 | Superwall vs. native StoreKit 2 + custom paywall? | Engineering / Founder | Concept §7 wants A/B — Superwall makes that one-day work vs. weeks. Confirmed default: Superwall. |
| TQ3 | TelemetryDeck vs. PostHog vs. Mixpanel? | Founder | TD wins on privacy + Swift-nativeness. Final choice tied to Brand §15. Confirmed default: TelemetryDeck. |
| TQ4 | Inferno watercolor shader — fall back to static area-fill on iPhone 11 or render at lower quality? | Engineering | Phase 1: static fallback. Phase 2: profile and decide. |
| TQ5 | HealthKit in v1 or Phase 2? | Founder | Currently Phase 2. Re-evaluate if onboarding answers show 70%+ of users would consent. |
| TQ6 | Bundle Fraunces variable font (~600KB) or fetch on first launch? | Design / Engineering | Mirrors Brand §19 open item. Default: bundle (no offline gap). |
| TQ7 | AHAP pattern authoring — by hand vs. via Captain AHAP / web tool? | Engineering | Hand-authored JSON for v1; six patterns is small enough. |
| TQ8 | iCloud sync on by default or opt-in? | Founder / Product | Privacy-purists say opt-in; UX says opt-in causes data loss on device upgrade. Default in this doc: **opt-in but prompted once on second launch.** |
| TQ9 | Add SwiftFormat *and* swift-format, or pick one? | Engineering | Default: swift-format only (Apple's). |
| TQ10 | Do we ship analytics in TestFlight builds or production-only? | Engineering | Default: production only. TestFlight gets crashes only. |
| TQ11 | Sign in with Apple at v1, or stay accountless? | Founder / Product | **Default: stay accountless.** Reconsider for v1.1 if support requests show cross-device restore friction. See §16.1. |
| TQ12 | If iCloud sync is opt-in and user declines, do we re-prompt later (e.g., after 4 photos)? | Product | **Default: never re-prompt as a popup.** Lives permanently in Settings → Privacy & data. §16.5. |
| TQ13 | When iCloud sync is toggled off, do we offer to purge the existing CloudKit data, or leave it (current default)? | Founder / Product | **Default: leave in place.** Toggling back on should "just work." Surface a small "Forget my iCloud copy" link in Settings → Privacy & data. |

---

## 19. What this architecture is NOT

To prevent scope creep, mirroring Concept §10 and `FLOWS_AND_SCREENS.md` §18:

- ❌ Not a server. We have no backend, no API, no Lambda. Every "server" we depend on (RevenueCat, Superwall, Sentry, TelemetryDeck) is a vendor.
- ❌ Not a multi-platform codebase. No React Native, no Flutter, no Compose Multiplatform. Native SwiftUI.
- ❌ Not an LLM-driven app. Anywhere "AI" might appear later, it must be additive, optional, and gated. Not a v1 dependency.
- ❌ Not an analytics fire-hose. We collect what we need to make product decisions and nothing else (§8.3).
- ❌ Not a haptic toy. Six patterns. Used with restraint everywhere except onboarding.
- ❌ Not a "trendy" stack — TCA, Coordinator, RIBs, VIPER. SwiftUI + `@Observable` + SwiftData. Boring on purpose so the brand can be the differentiator.

---

## 20. Change log

| Version | Date | Author | Notes |
|---|---|---|---|
| v1 (draft) | 2026-05-17 | iOS agent | First full pass. Locked stack + library inventory. |
| v1.1 (draft) | 2026-05-17 | iOS agent | Added §16 "Identity, Storage & Lifecycle". Clarified §3.3 to use SwiftData `@Attribute(.externalStorage)` so photos sync transparently when iCloud is enabled. Added TQ11–TQ13. |
| v1.2 (draft) | 2026-05-18 | iOS agent | Added §11.1 "Content production tools" — Midjourney as primary illustration source, Adobe Firefly for App Store creative, AE → Lottie pipeline. Petal mark explicitly excluded from AI generation. Cross-references Brand Guide §7.4. |
