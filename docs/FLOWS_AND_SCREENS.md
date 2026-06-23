# Petalo — Flows & Screens

> **Audience:** iOS engineering and product-design agents.
> **Source of truth for visuals/voice:** [`BRAND_GUIDE.md`](./BRAND_GUIDE.md). Source of truth for positioning: [`../reference docs/PETALO_CONCEPT.md`](../reference%20docs/PETALO_CONCEPT.md).
> **What this doc is:** the screen inventory, flow map, screen-by-screen behavior spec, and state matrix for Petalo v1 (iOS, SwiftUI).
> **What this doc is not:** a visual mockup file (design agent owns Figma) or an implementation plan (engineering agent owns the build plan).
> **Status:** v1, draft. Open items in §15.
> **Last updated:** 2026-05-17

---

## 0. How to read this doc

- **Screen IDs** (e.g., `S-OB-04`) are stable identifiers. Engineering uses them as view names; design uses them as Figma frame names; QA uses them as test IDs.
- **Flow IDs** (e.g., `F-ONB`) group screens into a user journey.
- Every screen entry follows the same template: **Purpose · Entry · Exit · UI · States · Copy · Telemetry · Brand mode · Open Qs**.
- All copy below is in the **expert-friend voice** (`BRAND_GUIDE.md` §3). Treat it as ship-ready unless flagged `[copy-draft]`.
- All references to colors, type, motion, haptics, and chart rules defer to `BRAND_GUIDE.md`. Do not invent new tokens here.
- Defaults: SwiftUI, light + dark, Dynamic Type to AX5, VoiceOver labels, one-handed reach (primary actions in bottom 60%).

---

## 1. Information Architecture

### 1.1 Top-level structure

After onboarding + paywall, the app is a **three-tab `TabView`**. No more.

| # | Tab | Symbol | Purpose | Brand mode |
|---|---|---|---|---|
| 1 | **Today** | `sun.max` (regular) | Today's gentle daily home: where you are in recovery, the day's one optional log, the next photo. | Quiet |
| 2 | **Timeline** | `photo.on.rectangle.angled` | The retention anchor. The photo grid + recovery curve + side-by-side. | Quiet |
| 3 | **Learn** | `book` | Bite-sized education + escalation guidance. | Quiet (with Bloom illustrations inside modules) |

Settings is **not a tab.** It is a gear icon in the top-right of Today (`S-TD-01`). This keeps the tab bar emotional ("Today / Timeline / Learn") not functional.

### 1.2 Flow map (high level)

```
Cold launch ──► Splash ──► first launch?
                              │
                ┌─────────────┴─────────────┐
                │                           │
              YES                          NO
                │                           │
                ▼                           ▼
         F-ONB (Onboarding)          paid + signed in?
                │                  ┌────────┴────────┐
                ▼                  │                 │
         F-PAY (Paywall) ────────► YES              NO
                │                  │                 │
                ▼                  ▼                 ▼
         F-TRIAL-START         Today tab        F-PAY (re-show)
                │
                ▼
         Today tab ◄── Tab bar ──► Timeline tab ◄──► Learn tab
            │                          │
            ├─► F-LOG (Daily shed log) │
            ├─► F-PHOTO (Weekly photo) ┘
            ├─► F-COMPARE (Side-by-side)
            ├─► F-MILESTONE (Milestone reveal)
            ├─► F-SETTINGS
            └─► F-EDU (Education module)
```

### 1.3 Flow inventory

| Flow ID | Name | Trigger | Duration | Frequency |
|---|---|---|---|---|
| `F-LAUNCH` | Cold launch + routing | App opened | < 1s | Every launch |
| `F-ONB` | Onboarding quiz + timeline + first photo | First launch | 3–5 min | Once |
| `F-PAY` | Paywall + trial start | End of onboarding (or re-entry if lapsed) | < 1 min | Once at signup; re-show if subscription lapses |
| `F-LOG` | Daily shed log | Today tab CTA or push | < 30s | Daily (optional) |
| `F-PHOTO` | Weekly photo capture | Today tab CTA or push | 60–90s | Weekly |
| `F-COMPARE` | Side-by-side comparison | Timeline cell or milestone CTA | < 1 min | Ad hoc |
| `F-MILESTONE` | Milestone reveal | Background unlock + Today card or push | 30s | ~6× across recovery window |
| `F-EDU` | Education module | Learn tab | 1–3 min | Ad hoc |
| `F-SETTINGS` | Settings, privacy, subscription | Gear in Today header | Ad hoc | Ad hoc |
| `F-ESCALATE` | Red-flag / "talk to a derm" | Learn entry or Today contextual surface | < 1 min | Ad hoc |
| `F-RESTORE` | Restore purchase | Paywall + Settings | < 30s | Ad hoc |
| `F-DELETE` | Delete account / wipe local data | Settings | < 1 min | Ad hoc (rare) |

---

## 2. Cross-screen scaffolding

These behaviors apply to every screen unless overridden.

### 2.1 Navigation patterns
- **Tab bar:** SwiftUI `TabView`, system tint = `Quiet/Accent`. Always visible inside the main app shell. Hidden during onboarding, paywall, photo capture, and any full-screen modal sheet.
- **Push navigation:** native `NavigationStack`. Back chevron uses system default (no custom labels).
- **Modal sheets:** for any flow with a discrete start/finish (daily log, photo capture, comparison, settings sub-pages). Sheets adopt a medium detent where data is short; full detent for capture and comparison.
- **No drawer / hamburger menu.** Ever.

### 2.2 Header pattern
- Today and Timeline: large title (`LargeTitle`, see `BRAND_GUIDE.md` §5.2), inline scroll collapse.
- Learn: large title until a module is opened, then inline back-only nav bar with the module title.
- Onboarding + paywall: no system nav bar. Custom Bloom-mode header with the petal mark.

### 2.3 Safe areas + one-handed reach
- Primary CTAs sit in the bottom 60% of the screen (concept §13 / brand §14).
- Secondary actions (skip, "later", help) go top-right or in the bottom-sheet handle area.

### 2.4 State conventions across screens

| State | Treatment |
|---|---|
| **Loading** | Skeleton in `Quiet/BGSecondary`, 1.6s shimmer (brand §13). No spinners on Today/Timeline. |
| **Empty** | Single petal mark + one warm sentence + one CTA (brand §13). |
| **Offline** | `Quiet/Warning` chip pinned under the nav bar: *"You're offline — we'll save this when you reconnect."* |
| **Error** | Inline sheet, take-the-blame copy. Never a system alert with raw error. |
| **Success** | Card-lift + soft `.success` haptic. 800ms confirmation. Auto-dismiss. |

### 2.5 Local-first contract (engineering)
Every screen that writes user data **must** persist locally first (SwiftData / Core Data + on-device file store for photos). Network is a future concern; v1 has no Petalo cloud (concept §13.8, §15 R8). iCloud sync uses the user's own iCloud (`NSPersistentCloudKitContainer` with the user's private DB), surfaced in Settings as a single toggle.

---

## 3. F-LAUNCH — Cold launch & routing

### S-LCH-01 — Splash

- **Purpose:** Bridge launch → routing decision without a flash of unstyled content.
- **UI:** Full-bleed `Bloom/Cream`. Centered watercolor petal mark (brand §6.2). No wordmark animation; mark fades in over 600ms (brand §9.2).
- **Logic:** Read `hasCompletedOnboarding`, `hasActiveEntitlement`. Hold splash ≤ 800ms (brand §13 loading), then route:
  - `!hasCompletedOnboarding` → `S-OB-01`
  - `hasCompletedOnboarding && !hasActiveEntitlement` → `S-PAY-01` (re-show paywall, see §5.7)
  - else → `S-TD-01` (Today)
- **Brand mode:** Bloom.
- **Telemetry:** `app_launch`, with `routed_to` enum.

---

## 4. F-ONB — Onboarding

**Goal:** in 3–5 minutes, deliver the **one emotional payload** (*you're not crazy, here's where you are, here's where you're going*) and earn the right to ask for the photo.

**Design principles for this flow:**
1. Bloom mode the whole way (cream backgrounds, watercolor petals, Fraunces headlines).
2. Single question per screen. Always one primary CTA in the bottom 60%.
3. Never ask anything we won't use. Each answer must visibly drive the personalized timeline screen later.
4. Progress dots top-center: 9 dots, lit as you advance. No percentage, no "step 3 of 9" text (too clinical).
5. The whole flow saves answers locally on each tap forward. Back is allowed and lossless.

### 4.1 Flow sequence

```
S-OB-01  Welcome
   │
S-OB-02  Reassurance
   │
S-OB-03  Weeks postpartum (single picker)
   │
S-OB-04  Contributing factors (multi-select)
   │
S-OB-05  Hair type / texture
   │
S-OB-06  Baseline self-assessment (1–5 visual scale)
   │
S-OB-07  Optional screening: PPD/PPA referral (concept §15 R7)
   │
S-OB-08  "Building your timeline…" interstitial
   │
S-OB-09  Personalized recovery timeline reveal
   │
S-OB-10  Photo intro ("Why we ask")
   │
S-OB-11  Photo permission prompt (system)
   │
S-OB-12  First photo capture
   │
S-OB-13  Photo confirmation + "saved to your iPhone"
   │
F-PAY  →  Paywall
```

### 4.2 Screen specs

#### S-OB-01 — Welcome
- **Purpose:** Earn the first tap. Set the brand.
- **UI:** Cream background. Centered watercolor petal. Below it, Fraunces hero: *"Postpartum hair changes — gently tracked."* Below that, `Bloom/Body`: *"In 3 minutes, we'll show you where you are in recovery and what to expect."* Single primary button (`Bloom/RoseDeep`): **"Begin"**. Tertiary text-only link bottom: *"I already have an account"* → restore flow.
- **States:** none.
- **Telemetry:** `onb_welcome_viewed`, `onb_welcome_begin_tapped`, `onb_welcome_restore_tapped`.

#### S-OB-02 — Reassurance
- **Purpose:** The core promise, up front. Trades a screen for trust.
- **UI:** Cream background. Petal motif at top. Fraunces line: *"Postpartum shedding is normal, temporary, and almost always recoverable."* Below: *"Most women in your situation start to see regrowth around month 6–8. We'll help you see it happening."* CTA: **"Show me my timeline"**.
- **Brand note:** This screen is **load-bearing**. It is the single line that converts most cold visitors. Do not soften it.
- **Telemetry:** `onb_reassurance_viewed`, `onb_reassurance_advanced`.

#### S-OB-03 — Weeks postpartum
- **Purpose:** Single most important data point (drives every personalization).
- **UI:** Headline: *"How many weeks since your baby was born?"* Below: a horizontal `Picker` from 0–104 (weeks), wheel style, default at week 16 (median entry point). Secondary text below picker shows the dynamic translation: *"≈ 4 months postpartum."*
- **Validation:** none — any value valid.
- **CTA:** **"Continue"** (always enabled).
- **Telemetry:** `onb_weeks_set` with value bucket.

#### S-OB-04 — Contributing factors
- **Purpose:** Personalization without demanding precision.
- **UI:** Headline: *"Anything else going on?"* Below: a set of toggle chips, multi-select, none required:
  - Breastfeeding
  - Trouble sleeping
  - High stress
  - Iron / vitamin D low in past labs
  - Thyroid condition (current or past)
  - Second-or-later baby
- Footer microcopy: *"We'll use this to fine-tune your timeline. Skip anything you'd rather not say."*
- **CTA:** **"Continue"** (always enabled; allow zero selections).
- **Telemetry:** `onb_factors_selected` with array.

#### S-OB-05 — Hair type / texture
- **Purpose:** Used in education content choice + photo guidance.
- **UI:** Headline: *"How would you describe your hair?"* Two single-select rows of options:
  - Texture: Straight · Wavy · Curly · Coily
  - Density (her perception): Fine · Medium · Thick
- Microcopy: *"There are no wrong answers. You can change this any time."*
- **CTA:** **"Continue"**.
- **Telemetry:** `onb_hair_set`.

#### S-OB-06 — Baseline self-assessment
- **Purpose:** Seed value for the recovery curve. Subjective, not clinical.
- **UI:** Headline: *"How would you describe your shedding right now?"* A visual 1–5 scale, each tick illustrated with a soft watercolor "amount of hair" cluster (concept §5 — *never ask the user to count individual hairs*). Below scale: dynamic caption per selected tick (e.g., 4 → *"More than usual — peak-shedding territory."*).
- **CTA:** **"Continue"**.
- **Telemetry:** `onb_baseline_set`.

#### S-OB-07 — Optional PPD/PPA screening
- **Purpose:** Concept §15 R7 — refer users with active PPD/PPA toward professional resources.
- **UI:** Headline: *"One quick check-in."* Body: *"Postpartum hair changes can be hard. If you've also been feeling persistently down, anxious, or disconnected for more than two weeks, please know support helps — a lot."* Single CTA: **"I'm doing okay"** advances. Tertiary link: **"Show me resources"** opens `S-ESC-01` (Postpartum Support International + Crisis line, in-app web view).
- **Tone:** soft, never gating. Never asks her to disclose.
- **Telemetry:** `onb_ppd_viewed`, `onb_ppd_resources_tapped`.

#### S-OB-08 — Building your timeline interstitial
- **Purpose:** Brief perceived-work moment to lend authority to the timeline reveal.
- **UI:** Cream background, petal mark with the gentle bloom motion (brand §9.2 milestone reveal scaled down). Caption fades through three lines, 1s each:
  - *"Looking at your week…"*
  - *"Comparing to research…"*
  - *"Building your timeline…"*
- **Duration:** 2.8s fixed, then auto-advance.
- **Telemetry:** `onb_interstitial_viewed`.

#### S-OB-09 — Personalized recovery timeline reveal
- **Purpose:** The "aha" moment. This screen is what every TikTok carousel promises.
- **UI:** Cream background, Fraunces headline: *"You're in month 4 — right at peak shedding."* Below, a custom Bloom-mode horizontal curve illustration spanning months 0–14 postpartum, with three labeled marks:
  1. **"You are here"** (current week, sage dot).
  2. **"Most stabilize"** (rose dot at her personalized stabilization week).
  3. **"Most see visible regrowth"** (gold dot at her personalized regrowth week).
- Below the chart, three short body lines, one per pillar: Reassurance · Evidence · Agency (brand §1).
- **CTA:** **"This is what I want to track"**.
- **Open Q:** Should this screen also show *"weeks until peak ends"* as a single number? Test in design.
- **Telemetry:** `onb_timeline_viewed`, `onb_timeline_advanced`.

#### S-OB-10 — Photo intro
- **Purpose:** Earn permission. Lower friction for the actual camera prompt.
- **UI:** Cream background, Fraunces line: *"One photo a week. That's the whole thing."* Body: *"Your photos stay on your iPhone — we never see them. In a few weeks, you'll be able to compare side by side and see your hair coming back."* CTA: **"Take my first photo"**. Tertiary: **"I'll do this later"** advances directly to paywall (penalizes timeline retention; accepted).
- **Telemetry:** `onb_photo_intro_viewed`, `onb_photo_intro_proceed_tapped`, `onb_photo_intro_skip_tapped`.

#### S-OB-11 — Photo permission prompt
- **Purpose:** Trigger `AVCaptureDevice.requestAccess(for: .video)` (camera) only. We do **not** request Photo Library access in v1 (we never read existing photos).
- **Logic:** If denied, show a Quiet-mode permission-denied state (brand §13 error) with a deep link to Settings.app. The first-photo flow can be skipped (advances to paywall with `firstPhotoTaken=false`).
- **Telemetry:** `permission_camera_requested`, `permission_camera_result`.

#### S-OB-12 — First photo capture (Bloom-tinted variant of `F-PHOTO`)
- **Purpose:** Make the first capture friendly, not clinical.
- **UI:** See §7.2 for the canonical photo capture screen. Onboarding variant overlays one Bloom microcopy line above the frame: *"Front of your head, hair parted naturally. Take your time."* No multi-angle prompt during onboarding — only the front-of-head shot is required.
- **Telemetry:** `onb_first_photo_captured`.

#### S-OB-13 — Photo confirmation
- **Purpose:** Anchor local-first (brand §15) + transition to paywall warmly.
- **UI:** Cream background. The captured photo shown small, top-center, with a soft cream-shifted frame. Below: *"Beautiful. Saved to your iPhone."* CTA: **"Continue"**.
- **Telemetry:** `onb_first_photo_confirmed`.

---

## 5. F-PAY — Paywall & trial start

### 5.1 Position & strategy
- **Trigger:** End of onboarding (after `S-OB-13` or `S-OB-10` skip).
- **Position to be A/B tested** per concept §7: *post-quiz vs. post-first-photo*. v1 ships **post-first-photo** as the default (first-photo conversion is the leading hypothesis; brand §17 lists trial card as screenshot slot 10).
- **Hard paywall** (concept §7) — no free tier, no skip button on first display. Tertiary "Restore purchase" and small "x" (dismiss → soft kill state, see §5.7) are allowed for compliance.
- **Mode:** Bloom on the hero, Quiet on the plan picker (deliberate handoff from emotion to decision).

### 5.2 Pricing surface (v1 plans)
Final prices owned by the business / pricing agent (concept §14). v1 ships these placeholders, with `StoreKit 2` product IDs the engineering agent registers in App Store Connect:

| Plan | ID (draft) | Display | Decoy / hero |
|---|---|---|---|
| Annual + 3-day free trial | `petalo.annual.v1` | *"$79 / year — billed yearly after 3-day trial"* | **Hero** (preselected, gold ring) |
| Monthly | `petalo.monthly.v1` | *"$14.99 / month"* | Decoy |
| Weekly | `petalo.weekly.v1` | *"$4.99 / week"* | Decoy |

### 5.3 Flow sequence

```
S-PAY-01  Hero paywall (Bloom, full)
   │
   ├─ tap "Start free trial"  ────► StoreKit purchase sheet
   │                                   │
   │                                   ▼
   │                             S-PAY-02  Trial start confirmation
   │                                   │
   │                                   ▼
   │                             S-TD-01 (Today, first paid session)
   │
   ├─ tap "See all plans"      ────► S-PAY-03  Plan comparison sheet
   │
   ├─ tap "Restore"            ────► F-RESTORE
   │
   └─ tap "x" (dismiss)        ────► S-PAY-04  Soft-kill state
                                         │
                                         ▼
                                   re-show paywall on next launch
```

### 5.4 Screens

#### S-PAY-01 — Hero paywall
- **Purpose:** Earn the trial start.
- **UI:** Bloom Cream → Peach gradient warming over 600ms (brand §9.2). Fraunces hero, top: *"Watch your hair come back."* Below the hero, three pillar lines in `Bloom/Body`:
  - *"A timeline based on your weeks postpartum"*
  - *"A side-by-side that proves the recovery"*
  - *"Honest, evidence-based education — no products to sell"*
- Centered Quiet-mode card (cream still, but with `Quiet/Accent` ring), holding:
  - Plan label: *"Annual — $79/year"*
  - Helper text: *"3-day free trial. Cancel any time."*
  - Primary CTA: **"Start free trial"** (`Quiet/Accent` button).
- Bottom row, small `Footnote` style: **"See all plans"** · **"Restore"** · **"Privacy"** · **"Terms"**.
- Top-right: small `xmark.circle` (44pt tap target).
- **Telemetry:** `paywall_viewed{position, variant}`, `paywall_cta_tapped`, `paywall_dismissed`.

#### S-PAY-02 — Trial start confirmation
- **Purpose:** Reassure post-purchase. Set expectations.
- **UI:** Cream background, single watercolor petal (brand §2 — "one watercolor flourish" handoff to Quiet). Fraunces: *"You're in."* Body: *"Your free trial runs until {date}. We'll send one gentle reminder the day before — never a surprise charge."* CTA: **"Take me to Today"** → `S-TD-01`.
- **Telemetry:** `trial_started{plan_id, trial_end_date}`.

#### S-PAY-03 — Plan comparison sheet
- **Purpose:** Anchor annual via decoys. Medium detent sheet.
- **UI:** Three rows: Annual (preselected, sage check, *"Best value — covers your full recovery"*), Monthly, Weekly. Each row shows price, billing cadence, and one-line value. Hero CTA changes label dynamically based on selection. Restore link at the bottom.
- **Telemetry:** `paywall_plans_viewed`, `paywall_plan_selected{id}`.

#### S-PAY-04 — Soft-kill state (paywall dismissed)
- **Purpose:** Compliance + gentle re-entry on next launch.
- **UI:** Single screen, cream background, petal mark. Headline: *"Your timeline is waiting whenever you're ready."* Single CTA: **"Start free trial"** → re-opens `S-PAY-01`. Secondary text-only: **"Restore purchase"**.
- **Note:** This is the screen the app shows on **every cold launch** until the user either subscribes or deletes the app. There is no functional Today/Timeline/Learn access without an active entitlement.
- **Telemetry:** `softkill_viewed`, `softkill_relaunched_paywall`.

### 5.5 Restore purchase (F-RESTORE)
- Trigger: tertiary link in paywall or Settings → Subscription.
- Behavior: `Transaction.currentEntitlements` → if found, set entitlement and route to Today; else show a calm sheet *"We couldn't find a Petalo subscription on this Apple ID. Want to start the trial?"* with a CTA back to `S-PAY-01`.

### 5.6 Refund / cancellation flow
- We do not build a custom cancel UI (Apple owns it). Settings → Subscription opens system Manage Subscriptions sheet.
- Brand commitment (`BRAND_GUIDE.md` §3.2): *"Gracious. No retention dark patterns."* No "are you sure?" interception screen.

### 5.7 Re-show paywall conditions
Re-show `S-PAY-01` (not the soft-kill) when:
- Cold launch after subscription lapse.
- User explicitly opens Settings → Subscription → "Resubscribe".
- App relaunch after a refund.

---

## 6. F-LOG — Daily shed log

**Concept §5 anchor:** lightweight (< 30s), visual scale only, **never asks the user to count individual hairs.**

### 6.1 Entry points
1. Today tab → "Today's log" card → tap.
2. Push notification (only if user opted in).
3. Long-press the Today tab icon → quick action *"Log today's shedding"* (iOS context menu).

### 6.2 Flow

```
S-LOG-01  Shed scale (modal sheet, medium detent)
   │
   ├─ tap a 1–5 tick           ► S-LOG-02  Optional context (one tap to add)
   │
   └─ swipe down to dismiss    ► Today (no save)
```

#### S-LOG-01 — Shed scale
- **Purpose:** The one daily input. Visual, soft.
- **UI:** Sheet, medium detent, `Quiet/BG`. Title: *"How was today?"* Below: five large `56×56pt` tiles in a row (brand §14), each illustrated with a watercolor cluster representing relative amount. Selecting a tile triggers a `.selection` haptic (brand §10) and reveals a dynamic caption beneath:
  - 1 → *"Barely any."*
  - 2 → *"A little — normal day."*
  - 3 → *"Noticeable."*
  - 4 → *"More than usual."*
  - 5 → *"A lot — peak day."*
- Footer: **"Save"** CTA appears after a tile is selected. Sage trend chip if today's pick is below the rolling 7-day average: *"Trending down vs. last week."*
- **No comparison to "average user."** Per concept §15 R7 + brand §12.
- **Telemetry:** `log_opened{entry}`, `log_value_set{value}`, `log_saved`.

#### S-LOG-02 — Optional context (one tap to add)
- **Purpose:** Capture sleep / stress / mood as optional one-tap markers. Never required.
- **UI:** Same sheet, expands to large detent on a *"Add a quick note?"* link tap. Reveals three rows of three chips each:
  - Sleep: 😴 well · 😐 okay · 😩 rough
  - Stress: 🌿 calm · 🌤 manageable · 🌩 high
  - Hair-day feel: ✨ good · 〰️ neutral · 💧 low
- (Emojis here are user-facing copy elements and acceptable; they do not violate the "no emoji in assistant output" rule, which scopes to engineering communications.)
- Selecting chips persists immediately; **no Save needed.** Sheet auto-dismisses 600ms after the last tap.
- **Telemetry:** `log_context_set{type, value}`.

### 6.3 Edge cases
- **Already logged today:** card on Today reads *"You've logged today — feel free to update."* Tapping opens `S-LOG-01` pre-selected.
- **Missed yesterday:** *not surfaced.* No "you missed a day" copy anywhere (brand §3 word list, §16 notifications).
- **No active subscription:** F-LOG inaccessible; entry attempts route to `S-PAY-04`.

---

## 7. F-PHOTO — Weekly photo capture

This is the **single most important retention surface** (concept §4, brand §11). Treat with care.

### 7.1 Entry points
1. Today tab → "Your week 5 photo is ready" card.
2. Timeline tab → top FAB **"Take this week's photo"**.
3. Weekly Sunday-morning push (user-selectable time).
4. Milestone reveal CTA *"Take today's photo to lock it in"*.

### 7.2 Flow

```
S-PH-01  Pre-capture guidance
   │
S-PH-02  Capture (live camera, sage frame overlay)
   │
S-PH-03  Preview + retake / continue
   │
   ├─ retake ─► back to S-PH-02
   │
S-PH-04  (optional) Next angle prompt (hairline → part → sides)
   │
S-PH-05  Done — confirmation ("saved to your iPhone")
```

#### S-PH-01 — Pre-capture guidance
- **Purpose:** Set framing expectations without lecturing.
- **UI:** Sheet, full detent, `Quiet/BG`. Soft illustration showing the angle being asked for (e.g., front-of-head silhouette). Single line: *"Center your part along the line. Natural light if you can."* Two CTAs side-by-side bottom: **"Start"** (primary) · **"Why these angles?"** (tertiary, opens an info sheet, see §10).
- **Telemetry:** `photo_capture_started{angle}`.

#### S-PH-02 — Capture
- **Purpose:** Take the photo.
- **UI:** Full-screen `AVCaptureSession`. Overlay:
  - Sage outline at 40% opacity in the shape of the current angle target (brand §11). Never red. Never shake.
  - One line of calm helper copy below the frame.
  - Bottom: 72pt circular shutter (`Quiet/Accent`). Left of shutter: **"Cancel"** text. Right of shutter: `arrow.triangle.2.circlepath` (front/back camera flip — defaults to front for parts/hairline, back for crown).
- **Behavior:** silent shutter. Captured image fades up over 400ms (brand §9.2). No flash animation. No countdown unless user opted in via Settings → Photo capture → *"3s self-timer"*.
- **Telemetry:** `photo_captured{angle, camera}`.

#### S-PH-03 — Preview + retake / continue
- **Purpose:** Give the user full control.
- **UI:** Captured image filling most of the screen on cream background. Bottom row: **"Retake"** text · **"Use photo"** primary button.
- **Telemetry:** `photo_kept{angle}`, `photo_retaken{angle}`.

#### S-PH-04 — Next angle (if multi-angle)
- **Purpose:** Optional chained capture across 4 angles (front, hairline, part, crown). User can stop after any angle.
- **UI:** Quick sheet: *"Take the next angle? (3 of 4)"*. CTAs: **"Yes, hairline"** · **"I'm done for today"**.
- **Default:** Only **front** is required per week. The other three are gently prompted but never required.
- **Telemetry:** `photo_angle_chain_continued{from, to}`, `photo_angle_chain_stopped{at}`.

#### S-PH-05 — Done
- **Purpose:** Anchor local-first.
- **UI:** Cream background, petal mark. *"Beautiful. Saved to your iPhone."* Below: *"Your week {N} photo is on your timeline."* CTA: **"See timeline"** (deep links to `S-TL-01`, scrolled to today). Tertiary: **"Done"** dismisses.
- **Telemetry:** `photo_session_completed{angles_count}`.

### 7.3 Storage model (eng note)
- Photos stored in app's `Application Support/Petalo/Photos/` as JPEG (quality 0.92), file-protected (`.completeUntilFirstUserAuthentication`).
- Metadata (week, angle, capture date, optional notes) in SwiftData with a `PhotoAsset` model pointing at the file URL.
- iCloud sync (opt-in in Settings) replicates via `NSPersistentCloudKitContainer` into the user's private CloudKit DB. Petalo never holds a key, never operates a server-side store.

### 7.4 Edge cases
- **Camera permission denied at capture:** show a Quiet sheet with one CTA *"Open Settings"*.
- **Out of storage:** detected via `URLResourceKey.volumeAvailableCapacityForImportantUsageKey`; show calm sheet *"Your iPhone is low on space. The photo wasn't saved."* with **"Try again"**.
- **App backgrounded mid-capture:** discard the in-flight buffer, return to `S-PH-01` on resume.

---

## 8. F-COMPARE — Side-by-side photo comparison

**Brand §11:** *"The image is the hero; the UI disappears."*

### 8.1 Entry points
1. Timeline cell long-press → *"Compare with…"*.
2. Today's milestone card → *"See your before"*.
3. Timeline header CTA *"Compare"*.

### 8.2 Flow

```
S-CMP-01  Pick two weeks (or accept default: week 1 vs. latest)
   │
S-CMP-02  Side-by-side viewer
```

#### S-CMP-01 — Picker
- **UI:** Full-detent sheet. Two horizontally scrolling thumbnail rows labeled *"From"* and *"To"*. Default selection: oldest available photo + most recent photo. Auto-detected angle match (front-front, etc.); mismatched angles surfaced with a one-line warning *"These are different angles. Pick two of the same angle for a cleaner comparison."*
- **CTA:** **"Compare"** (always enabled).

#### S-CMP-02 — Viewer
- **UI:** Two photos stacked vertically (portrait) or side-by-side (landscape, when the device is rotated). No frame, no chrome between them. Dates in `Caption` style bottom-left and bottom-right (brand §11).
- **Interaction:** swipe-to-scrub between any two weeks in the timeline, spring response 0.4, damping 0.85 (brand §9.2 — the *one* place we use a spring). Pinch-zoom shared between both photos.
- **Privacy guard:** built-in "Share" affordance is **off** in v1. We do not want users casually sharing scalp photos without thought. (May revisit in v2 with a watermarked, opt-in share sheet.)
- **Telemetry:** `compare_opened`, `compare_weeks{from_week, to_week}`.

---

## 9. F-MILESTONE — Milestone reveal

### 9.1 Milestones (v1)
~6 unlocks across the recovery window, calmly celebrated (brand §3.2, §9.2):

| # | Trigger | Title |
|---|---|---|
| M1 | First photo captured | *"You started."* |
| M2 | First weekly photo after onboarding | *"One week down."* |
| M3 | 4 weekly photos in a row | *"A month of you."* |
| M4 | Peak shedding week passed (per personalized timeline) | *"You're past the peak."* |
| M5 | First photo flagged as "stabilization" by personalized model | *"It's slowing down."* |
| M6 | First photo flagged as "visible regrowth" | *"It's coming back."* |

Detection is heuristic on `weeksSinceBirth + photoCount`, not on image analysis. (No CV in v1 per concept §10.)

### 9.2 Surface
- A **Today card** appears for 7 days after unlock with a CTA *"See your moment"*.
- Optional push (off by default).
- No badge on app icon. No tab dot. (Brand §16.)

#### S-MS-01 — Reveal screen
- **UI:** Cream background. Watercolor petal in the gentle bloom motion (brand §9.2). Fraunces line per milestone. Below: one body sentence of plain-English context. CTA: **"See your before"** → `F-COMPARE` with M-relevant photos preselected. Tertiary: **"Close"**.
- **Telemetry:** `milestone_unlocked{id}`, `milestone_viewed{id}`, `milestone_compared_from{id}`.

#### S-MS-02 — Milestones library
- **Entry:** Timeline tab → top-right *"Milestones"*.
- **UI:** Vertical list of all milestones (locked + unlocked), each as a card with the petal mark. Locked rows show a faint sage outline + one-line preview *"You'll see this when…"*.

---

## 10. Today tab — F-TD

The daily home. **Calmest screen in the app.** First thing she sees on every launch after onboarding.

### S-TD-01 — Today
- **Purpose:** Tell her where she is, give her one optional log, surface the next photo, hold any active milestone.
- **Layout (top to bottom):**
  1. **Header.** Large title *"Today"* with the date as `Subheadline` below. Top-right gear icon → Settings.
  2. **"Where you are" card** (`Quiet/BGSecondary`). One Fraunces line: *"Month {n} postpartum — {phase}."* Below, single-line body: *"Most women in your situation see stabilization around week {x}."* Tapping the card opens an inline read-only view of the personalized timeline (`S-OB-09` redux, no CTA).
  3. **Today's shed log card.** If unlogged, *"How was today?"* + a row of the 5 tiles inline (tap routes to `F-LOG`). If logged, *"Logged: 'A little — normal day.' Tap to update."*
  4. **This week's photo card.** Two states:
     - *"Your week {n} photo is ready when you are."* + CTA **"Take it"** → `F-PHOTO`.
     - *"This week: captured ✓. See it on your timeline."* + CTA **"Open timeline"**.
  5. **Active milestone card** (only if a milestone unlocked in the last 7 days). Petal mark + milestone title + CTA **"See your moment"** → `F-MILESTONE`.
  6. **One Learn nudge** (rotating, never the same module twice in a row). Title + 1-line teaser + tap → Learn module.
- **Empty states:** First post-onboarding session shows only cards 1, 3, 4 — milestone card hidden, learn nudge hidden until session 2.
- **Pull-to-refresh:** allowed but cosmetic (data is local). Light haptic + 600ms shimmer.
- **Telemetry:** `today_viewed`, `today_card_tapped{card_id}`.

---

## 11. Timeline tab — F-TL

The retention anchor. Protect ruthlessly (concept §4).

### S-TL-01 — Timeline (default view)
- **Layout:**
  1. **Header.** Large title *"Timeline"*. Top-right: **"Compare"** (text button) + overflow `ellipsis.circle` (→ Milestones, → Calm mode toggle, → Export).
  2. **Recovery curve card.** A 12–16 week rolling view, single rose line on sage area-fill (brand §12). Y-axis unitless. X-axis week labels. Caption below: *"Your shed log over the past 12 weeks. Weekly averages."* If **Calm mode** is on, the curve renders as a single soft shape with no numerics.
  3. **Photo grid.** Defaults to "Front" angle only; segmented control under the grid lets her swap to Hairline / Part / Crown. Cells are 3-up (portrait) or 4-up (regular size class). Each cell labeled with the week number (`Caption`).
  4. **Sticky FAB bottom-right:** **"Take this week's"** (`Quiet/Accent`, petal `+` glyph). Hidden if this week's front photo already captured.
- **Cell interactions:**
  - Tap → `S-TL-02` (single-photo viewer).
  - Long-press → action menu: *"Compare with…"*, *"Add note"*, *"Delete"* (destructive).
- **Empty state:** Single petal + *"You'll see your timeline here once you take your first photo."* + **"Take it"**.

### S-TL-02 — Single-photo viewer
- **UI:** Photo full-bleed on cream-shifted background. Header: week label + date. Below: optional note (tap to edit). Bottom: **"Compare"** action → `F-COMPARE` with this photo preselected as one side.

### S-TL-03 — Notes overlay
- **UI:** Inline `TextEditor` sheet, medium detent. Single line caption above: *"A note to your future self."* Save on blur.

### S-TL-04 — Calm mode (Settings toggle, surface in Timeline overflow)
- **Behavior:** Hides numerics from the recovery curve and the shed log. Concept §15 R7. Persists across sessions.

### S-TL-05 — Export
- **Behavior:** Generates a single PDF in `Quiet` style — the recovery curve + the photo grid (front angle only) + dates. Saved to Files via system share sheet. **No identifying chrome.** *"This is for you, or for your doctor."*

---

## 12. Learn tab — F-EDU

Bite-sized, illustrated, sourced. Concept §5.

### 12.1 Architecture
- A **Library** screen with grouped sections:
  - "What's happening" (biology)
  - "What actually helps" (sleep, iron, vitamin D, scalp care)
  - "Marketing vs. evidence" (honest takes)
  - "When to see a dermatologist" (escalation)
- Each module = 4–8 illustrated cards swiped horizontally.

### Screens

#### S-LRN-01 — Library
- **UI:** Large title *"Learn"*. Grouped list, each row a module preview (title + 1-line teaser + small Bloom illustration thumbnail). New / unread badge as a small sage dot only.
- **Filter / search:** none in v1. Library is small enough.

#### S-LRN-02 — Module reader
- **UI:** Horizontal pager, one card per page, swipe to advance. Each card is Bloom-mode (cream background, Fraunces title, watercolor illustration top, 2–4 lines of body, optional citation as footnote tap). Bottom: progress dots + "Done" on last card.
- **Citations:** tappable footnote opens an in-app web view (`SFSafariViewController`) to the source URL.

#### S-LRN-03 — Escalation card (`F-ESCALATE`)
- **Surface:** appears as a fixed card at the top of the *"When to see a dermatologist"* module, and as a contextual card on Today if user has logged 5+ at level 5 in the past 14 days **and** is > 9 months postpartum.
- **Copy:** *"If shedding is heavy past 9 months, or you're seeing wide thinning at the part, it's worth a 15-minute derm visit. Here's what to bring up."* + bullet list of three questions to ask.
- **Behavior:** never an alarm. No red. Sage-toned. `Quiet/Warning` chip only.

---

## 13. Settings — F-SETTINGS

Sheet, full detent, opened from Today's gear icon.

### S-SET-01 — Settings root
Grouped list (`InsetGroupedListStyle`):
- **You**
  - Name (optional, default empty)
  - Weeks postpartum *(editable)*
  - Hair type *(editable)*
- **Subscription**
  - Current plan + renewal date
  - Manage subscription (deep-link to system sheet)
  - Restore purchase
- **Notifications**
  - Weekly photo reminder (toggle + day + time)
  - Milestone unlocks (toggle, off by default)
  - Education drops (toggle, off by default)
- **Photo capture**
  - Default to multi-angle prompt (toggle)
  - 3-second self-timer (toggle)
  - Default front camera vs. back camera
- **Privacy & data**
  - Sync to your iCloud (toggle — `NSPersistentCloudKitContainer`)
  - Export my data (→ Files)
  - Delete my data (→ `F-DELETE`)
  - Privacy commitment (→ `S-SET-02`)
- **Display**
  - Calm mode (toggle)
  - Appearance (Light / Dark / System)
  - Dynamic Type (deep-link to Settings.app)
- **About**
  - Petalo version
  - Send feedback (mailto)
  - Acknowledgements
  - Terms of Service
  - Privacy Policy

#### S-SET-02 — Privacy commitment
- Single screen, Quiet mode. Plain-English: *"Your photos live on your iPhone (and your iCloud, if you've enabled it). We never see them. We never sell your data."* (Brand §15, verbatim.)

### F-DELETE — Delete my data
- Two-step confirmation (system `ActionSheet` then text-entry confirm typing *"delete"*).
- On confirm: wipe SwiftData store + delete `Photos/` directory + CloudKit zone purge if iCloud sync is on. Restart into onboarding.
- Subscription is **not** cancelled by data deletion — copy must say so explicitly. *"To cancel your subscription, use Manage Subscription in Settings."*

---

## 14. Notifications — full copy library

Per brand §16. Off by default for milestones and education. Weekly photo reminder is on by default but configurable.

| ID | Cadence | Title | Body |
|---|---|---|---|
| `n_photo_weekly` | 1×/week, user-set time, default Sun 9:00 | *Petalo* | *"Whenever you have a sec — your week {n} photo is ready when you are."* |
| `n_milestone_peak` | Once at M4 unlock | *Petalo* | *"You've passed peak shedding. Want to see your before?"* |
| `n_milestone_regrowth` | Once at M6 unlock | *Petalo* | *"It's coming back. Want to compare?"* |
| `n_edu_drop` | ≤ 1×/week | *Petalo* | *"A short read for you: 'What iron actually does for hair.'"* |
| `n_reengage_14d` | Once after 14 idle days | *Petalo* | *"Your timeline is here whenever you want it. No pressure."* |
| `n_trial_d2_reminder` | T-1 day from trial end | *Petalo* | *"Your free trial ends tomorrow. We'll never charge you by surprise — here's the date."* |

Hard rules (brand §16):
- No pushes between 22:00 and 07:00 local.
- No push within 4 hours of an in-app session.
- No badge counts.
- No streak language anywhere.
- `n_reengage_14d` fires once. Never repeated.

---

## 15. Edge cases & system flows

| Case | Behavior |
|---|---|
| **Camera permission denied** | Quiet sheet with one CTA *"Open Settings"*. F-PHOTO entry points hidden until granted. Today's photo card swaps to *"Camera access is off — re-enable in Settings to keep your timeline going."* |
| **Photo Library permission** | Not requested in v1. We never read existing photos. |
| **Notification permission denied** | Settings → Notifications shows toggles disabled with one-line *"Notifications are off in iOS Settings."* + system deep link. |
| **Subscription lapsed mid-session** | App allows the current session to complete; on next cold launch routes to `S-PAY-04` soft-kill. |
| **App restore on new device** | Cold launch → `S-PAY-04` if Sign in with Apple ID surfaces no entitlement, else routes to `S-TD-01` with empty timeline. iCloud sync repopulates the timeline asynchronously; show a single Quiet skeleton bar *"Restoring your photos from iCloud…"*. |
| **Offline** | All flows fully functional except StoreKit (paywall) and SFSafariViewController (citations). Education modules cached locally at first launch. Offline chip pinned under nav bar. |
| **Low storage** | Photo capture shows calm error sheet (§7.4). Daily log still works. |
| **Locale: non-English at v1** | We ship English-only at v1. iOS routes English as fallback. Add a small *"Currently English only. More languages soon."* line in Settings → About. |
| **Right-to-left language** | n/a v1. |
| **System dark mode** | All Quiet surfaces respect system; all Bloom surfaces have hand-built dark variants (brand §4.4). |
| **Reduce Motion / Reduce Transparency / Increase Contrast** | Honored per brand §14. |
| **VoiceOver on photo cells** | Label: *"Week {n} photo, captured {date}. Double-tap to view. Three-finger swipe to compare with another week."* |
| **App backgrounded during onboarding** | Resume at the last completed `S-OB-*` screen. Onboarding answers persisted on each forward tap (§4 principle 5). |
| **Refund issued** | StoreKit transaction event flips `hasActiveEntitlement` to false. Next launch routes to `S-PAY-04`. Existing photos preserved. |
| **Multiple iCloud accounts** | Each Apple ID gets its own private store. We surface the active iCloud account in Settings → Privacy & data so she sees which iCloud is in use. |
| **AppKit / Mac Catalyst** | Out of scope v1. iOS only. |
| **iPad** | Out of scope v1, but layout must not break at iPad sizes (use system size classes; no fixed widths). |

---

## 16. Screen inventory (one-look table)

| ID | Screen | Flow | Brand mode | Detents / Type |
|---|---|---|---|---|
| `S-LCH-01` | Splash | F-LAUNCH | Bloom | Full |
| `S-OB-01` | Welcome | F-ONB | Bloom | Full |
| `S-OB-02` | Reassurance | F-ONB | Bloom | Full |
| `S-OB-03` | Weeks postpartum | F-ONB | Bloom | Full |
| `S-OB-04` | Contributing factors | F-ONB | Bloom | Full |
| `S-OB-05` | Hair type / texture | F-ONB | Bloom | Full |
| `S-OB-06` | Baseline self-assessment | F-ONB | Bloom | Full |
| `S-OB-07` | PPD/PPA screening | F-ONB | Bloom | Full |
| `S-OB-08` | Building your timeline (interstitial) | F-ONB | Bloom | Full |
| `S-OB-09` | Personalized timeline reveal | F-ONB | Bloom | Full |
| `S-OB-10` | Photo intro | F-ONB | Bloom | Full |
| `S-OB-11` | Camera permission (system) | F-ONB | system | n/a |
| `S-OB-12` | First photo capture | F-ONB | Quiet (Bloom microcopy overlay) | Full |
| `S-OB-13` | Photo confirmation | F-ONB | Bloom | Full |
| `S-PAY-01` | Hero paywall | F-PAY | Bloom (Quiet card) | Full |
| `S-PAY-02` | Trial start confirmation | F-PAY | Bloom | Full |
| `S-PAY-03` | Plan comparison sheet | F-PAY | Quiet | Medium |
| `S-PAY-04` | Soft-kill paywall | F-PAY | Bloom | Full |
| `S-TD-01` | Today | F-TD | Quiet | Tab |
| `S-LOG-01` | Shed scale | F-LOG | Quiet | Medium → Large |
| `S-LOG-02` | Optional context | F-LOG | Quiet | Large |
| `S-PH-01` | Pre-capture guidance | F-PHOTO | Quiet | Full sheet |
| `S-PH-02` | Capture | F-PHOTO | Quiet | Full (camera) |
| `S-PH-03` | Preview / retake | F-PHOTO | Quiet | Full |
| `S-PH-04` | Next angle | F-PHOTO | Quiet | Medium |
| `S-PH-05` | Done | F-PHOTO | Bloom | Full |
| `S-CMP-01` | Compare picker | F-COMPARE | Quiet | Full sheet |
| `S-CMP-02` | Compare viewer | F-COMPARE | Quiet | Full |
| `S-MS-01` | Milestone reveal | F-MILESTONE | Bloom | Full |
| `S-MS-02` | Milestones library | F-MILESTONE | Quiet | Push |
| `S-TL-01` | Timeline (default) | F-TL | Quiet | Tab |
| `S-TL-02` | Single-photo viewer | F-TL | Quiet | Push |
| `S-TL-03` | Notes overlay | F-TL | Quiet | Medium |
| `S-TL-04` | Calm mode toggle | F-TL | Quiet | Inline |
| `S-TL-05` | Export | F-TL | Quiet | System share sheet |
| `S-LRN-01` | Learn library | F-EDU | Quiet | Tab |
| `S-LRN-02` | Module reader | F-EDU | Bloom | Push |
| `S-LRN-03` | Escalation | F-ESCALATE | Quiet | Push / contextual card |
| `S-SET-01` | Settings root | F-SETTINGS | Quiet | Full sheet |
| `S-SET-02` | Privacy commitment | F-SETTINGS | Quiet | Push |

**Total v1 screens: 38** (excluding system-owned: StoreKit purchase sheet, Manage Subscription, system permission prompts, system share sheet).

---

## 17. Open questions (for design + product agents)

These are intentionally deferred. Resolve in v1.1 of this doc.

| # | Question | Owner | Notes |
|---|---|---|---|
| Q1 | Paywall position — post-quiz vs. post-first-photo as v1 default? | Product / pricing | Default in this doc is post-first-photo. Concept §7 calls for A/B test. |
| Q2 | Should `S-OB-09` (timeline reveal) include a "weeks until peak ends" big-number element? | Design | Concept §5 stresses gentle visualization; might be too anxiety-amplifying. |
| Q3 | Milestone detection — pure heuristic (current spec) or quietly CV-assisted in v1.1? | Engineering / clinical | Concept §10 forbids AI-led; quietly assisting is allowed later. |
| Q4 | Calm mode — opt-in toggle (current spec) or proactively prompted after a high-stress log streak? | Product | Risk of being patronizing if proactive. |
| Q5 | Single-angle (front) vs. four-angle weekly cadence — what % of users opt-in to multi-angle? | Engineering / analytics | Instrument from day 1; default off. |
| Q6 | Notes on photo cells — visible affordance or hidden in long-press menu? | Design | Current spec: long-press only. May be too discoverable-poor. |
| Q7 | Compare-share — keep off in v1 or ship watermarked, opt-in share in v1.1? | Product / legal | Off in v1 per §8.2. |
| Q8 | Onboarding personalization — do we ever ask race / ethnicity for clinical accuracy? | Clinical advisor | Default: no, until a clinical advisor explicitly endorses why and how. |
| Q9 | Petalo flower mark — locked single petal, or variant set (3 petals in a small set)? | Design | Brand §6.2 says single mark; design agent has discretion (concept §6). |
| Q10 | Dark-mode launch screen — Bloom dark variant or system black? | Design | Current spec: Bloom dark variant (warm near-black). |

---

## 18. Out of scope (v1)

A short list to repel scope creep. Mirrors concept §10.

- ❌ No social, sharing, comments, community, comparisons to other users.
- ❌ No marketplace, supplement affiliate links, product reviews.
- ❌ No telehealth, doctor matchmaking, prescriptions.
- ❌ No AI chat, AI coach, AI insights as a headline feature.
- ❌ No Android, no Mac, no watchOS, no widgets (deferred to v1.1+).
- ❌ No streaks, badges, leaderboards, "you missed a day" copy.
- ❌ No symptom prediction beyond the personalized timeline reveal.
- ❌ No data collection or telemetry on photo content. Telemetry is event-level only, never image-level.

---

## 19. Change log

| Version | Date | Author | Notes |
|---|---|---|---|
| v1 (draft) | 2026-05-17 | iOS agent | First full pass. Mirrors brand guide v1 and concept v1. |
