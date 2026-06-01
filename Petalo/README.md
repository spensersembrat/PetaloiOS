# Petalo

iOS app for postpartum hair recovery — weekly photos, daily shed log, personalized recovery timeline, bite-sized education. Hard paywall, no free tier, $79/yr hero plan.

> Read `docs/` for the source of truth on product, brand, flows, and architecture. This README is a working-engineer's index, not a spec.

---

## Status

**Pass 1 (this commit):** foundations + full F-ONB onboarding flow (S-OB-01 → S-OB-13) wired to a placeholder paywall + first-photo capture. Uses placeholder personalization math (P0-1), placeholder paywall UI, placeholder Learn TOC. Builds cleanly for iOS Simulator on Xcode 16.3.

**Not yet shipped:**

- Real paywall UI (Superwall remote pages — needs keys + dashboard).
- Today / Timeline / Learn tabs are stubs.
- Compare view, milestones, settings sub-screens.
- Inferno watercolor shader (see *Known caveats* below).
- Real personalization math (P0-1 final algorithm).
- Final pricing wiring (P0-2 product IDs from RevenueCat).
- Real Learn module bodies (P0-3 — only the TOC is in).

See `docs/PRE_ENGINEERING_CHECKLIST.md` for the full punchlist.

---

## Requirements

- macOS 14.0+
- Xcode 16.3+
- iOS 17.0+ simulator or device
- Apple Developer team for code signing (already set: `GY297M989G`)

No CocoaPods, no Carthage. Swift Package Manager only.

---

## Build & run

```bash
cd Petalo
xcodebuild -project Petalo.xcodeproj \
           -scheme Petalo \
           -destination "generic/platform=iOS Simulator" \
           -configuration Debug \
           build
```

Or open `Petalo.xcodeproj` in Xcode and ⌘R against any iPhone simulator (15 Pro+ recommended for the photo capture flow). See `BUILD.md` for first-time setup, API key wiring, and troubleshooting.

---

## Architecture at a glance

```
App/        SwiftUI entry, routing, theme tokens (colors, type, spacing, motion)
Features/   One folder per F-* feature (Onboarding, PhotoCapture, Paywall, Today, …)
Core/       Persistence, photos, haptics, analytics, subscription, notifications, routing
Domain/     SwiftData @Model types + personalization math
Resources/  AHAP haptic patterns, Lottie JSON, illustrated assets
Config/     .xcconfig (deployment target, SDK keys, build flags)
```

Pattern: **MV** (Model–View) with `@Observable` stores. No MVVM, no Coordinator, no Combine.

State container: **SwiftData** with `@Attribute(.externalStorage)` for photo blobs and opt-in `NSPersistentCloudKitContainer` sync to the user's private iCloud. **Zero Petalo server.**

Camera: **AVFoundation** (`AVCaptureSession`), silent shutter, EXIF stripped on save.

Subscription: **Superwall** (paywall UX + A/B) on top of **RevenueCat** (entitlement state).

Telemetry: **TelemetryDeck** (privacy-first product) + **Sentry** (crashes + 10% perf trace). Anonymous hashed install UUID — no PII, no IDFA, no Apple ID.

Haptics: custom **Core Haptics** AHAP library (`Resources/Haptics/`) routed through `HapticEngine`.

For the full picture, read `docs/TECHNICAL_ARCHITECTURE.md`.

---

## Brand mode reminder

The app ships two visual modes (`docs/BRAND_GUIDE.md` §2):

- **Bloom** — acquisition surfaces (splash, onboarding, paywall, marketing). Warm cream, Fraunces, illustrated petals.
- **Quiet** — daily-use surfaces (Today, Timeline, Learn, Settings, Compare). Soft white, SF Pro, near-zero ornament.

Onboarding uses `BloomScreen` + Bloom palette. Tabs use Quiet palette + SF Pro. Don't mix.

---

## Known caveats

- **Inferno (watercolor Metal shader) is not in SPM.** The repo at `github.com/twostraws/Inferno` is an Xcode showcase project, not a Swift package. When we want the watercolor wash on the timeline / paywall hero, we'll vendor the relevant `.metal` + Swift wrapper into `Petalo/Resources/Shaders/`. Tracked as TODO in `BUILD.md`.
- **All third-party API keys are `PLACEHOLDER`.** RevenueCat, Superwall, Sentry, TelemetryDeck. Subscription + paywall + telemetry no-op until they land. See `BUILD.md`.
- **No Petalo app icon yet.** `Assets.xcassets/AppIcon.appiconset` is empty — final mark coming from brand once illustration is locked.
- **Lint:** `.swiftlint.yml` is configured but SwiftLint isn't a build-phase yet. Run `swiftlint` manually until we wire it into Xcode Cloud.
