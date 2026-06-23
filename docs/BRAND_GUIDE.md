# Petalo — Brand Guide

> **Audience:** iOS engineering, design, content, and ASO agents.
> **Source of truth:** This guide. Defers to `reference docs/PETALO_CONCEPT.md` on positioning. All visual decisions below derive from §4, §6, and §13 of the concept.
> **Status:** v1, locked for launch. Open token values are flagged "TBD" or "Draft".
> **Last updated:** 2026-05-17 (v1.1 — added §7.4 Production Pipeline + §7.5 Asset Role Matrix; original token system unchanged.)

Companion doc: [`FLOWS_AND_SCREENS.md`](./FLOWS_AND_SCREENS.md).

---

## 1. Brand Essence

| | |
|---|---|
| **Name** | Petalo |
| **Tagline (internal)** | Track. Understand. Regrow. |
| **Tagline (App Store subtitle)** | *Track & Regrow Postpartum Hair* |
| **Promise** | "In 6–8 months, your hair will recover. Petalo helps you see the timeline, prove the recovery is happening, and act on what's in your control." |
| **Three pillars** | Reassurance · Evidence · Agency |
| **Personality** | Warm. Calm. Expert-friend. Honest. Botanical. |
| **Anti-personality** | Clinical. Bro-coded. Barbie-coded. Streak-gamified. Saccharine. Alarmist. |

**Single-sentence brand test.** *Would a sleep-deprived new mom at 2am find this comforting or stressful?* If stressful, redesign.

---

## 2. The Two-Mode System

Petalo uses **two visual modes**, intentionally. Mixing them breaks the brand.

| Mode | Used on | Goal | Aesthetic |
|---|---|---|---|
| **A — Bloom (acquisition)** | TikTok carousels, Instagram, App Store screenshots, the marketing site, onboarding hero moments, paywall, milestone celebrations | Seduce. Make her stop scrolling. Earn the tap. | Warm, illustrated, feminine, botanical. Watercolor + soft-shape illustration. Carousel-native. Display serif headlines over cream backgrounds. |
| **B — Quiet (in-app)** | Today, Timeline, Learn, Settings, every daily-use surface | Get out of her way. Feel like Apple Health. | System backgrounds, SF Pro typography, gentle motion, restrained color. Botanical motifs reduced to a single accent (a petal mark, a soft gradient). |

**Rule:** Mode A seduces. Mode B sustains. Acquisition surfaces should feel like a Sunday-morning carousel post. In-app surfaces should feel like she opened Health.app and it happened to be designed for her.

**Transition moment.** The handoff from Mode A → Mode B happens immediately after the paywall. The first post-paywall screen should still hold one watercolor flourish (a soft petal mark), then the rest of the app drops into Quiet.

---

## 3. Voice & Tone

### 3.1 Voice (always-on)
- **Knowledgeable older sister who has been through this.**
- Reassuring without saccharine.
- Honest without scary.
- Specific. We use real numbers and real biology, gently.
- Never apologizes for the user. Never apologizes to the user.

### 3.2 Tone (situational)

| Context | Tonal dial |
|---|---|
| Onboarding & first paywall | Warmest. Most reassuring. "You're not crazy." |
| Daily log | Light, frictionless. One sentence, no exclamation points. |
| Weekly photo capture | Gentle prompt, no pressure. "Whenever you have a sec today." |
| Milestone reveal | Calmly celebratory. Never confetti-explosion. |
| Education modules | Expert-friend explainer. Specific. Sourced. |
| Escalation / red-flag screen | Direct, calm, non-alarmist. "Here's what to ask your dermatologist." |
| Push notifications | Soft, low-frequency. Never shame, never streak-coded. |
| Errors | Take the blame ourselves. "Something on our end. Try again in a sec." |
| Refund / cancellation | Gracious. No retention dark patterns. |

### 3.3 Copy do / don't

**Do say:**
- "You're not crazy. This is normal."
- "Here's what's happening, and when it usually ends."
- "Most women in month 4 are right where you are."
- "Your week-12 photo is here. Want to compare it to week 1?"
- "Iron and sleep are two of the few things actually shown to help."

**Don't say:**
- ❌ "Don't worry, mama!" (infantilizing)
- ❌ "Severe shedding could indicate…" (alarmist)
- ❌ "Boost your hair with our science-backed system" (marketing-speak)
- ❌ "You missed 3 days! Don't break your streak!" (gamified shame)
- ❌ "Get your old self back" (implies she's broken)
- ❌ "Cure / regrow / treat" anywhere in App Store creative or push (medical-claim risk per concept §15 R5)

### 3.4 Word list

**Use:** *recovery, shedding, regrowth, timeline, gentle, normal, temporary, your hair, your photos, your timeline, evidence, calm, postpartum, week, month, hairline, density, scalp.*

**Avoid:** *cure, treat, boost, fix, lose, loss (use "shedding"), suffer, mama, queen, slay, journey (overused), warrior, fight, battle.*

### 3.5 Inclusivity

- Default term: **postpartum women / postpartum moms**. (Concept §3 names this audience explicitly.)
- Where natural, also use **"new parents"** in education content addressing partners or non-birthing parents.
- Skin tone in illustration: rotate across the full range; never default to one.

---

## 4. Color System

Two palettes — one for each mode — sharing the same neutrals.

### 4.1 Token model

All colors are stored as semantic tokens (e.g., `Color.Surface.primary`) with light/dark variants. Hex values are the **draft** and may shift ±5% during high-fidelity design; the *relationships* are locked.

### 4.2 Bloom palette (acquisition / hero moments)

| Token | Hex (light) | Use |
|---|---|---|
| `Bloom/Cream` | `#FAF6F1` | Carousel and hero backgrounds. The "morning light" base. |
| `Bloom/Peach` | `#F8E1CE` | Soft warmth wash, paywall background, sunrise gradients. |
| `Bloom/DustyRose` | `#E8B5B0` | Primary brand accent. Petal motif. Hero buttons. |
| `Bloom/RoseDeep` | `#C58A85` | Hover / pressed state for primary on Bloom surfaces. |
| `Bloom/Sage` | `#9DAE94` | Botanical accent. "Things growing." Charts secondary. |
| `Bloom/SageMist` | `#C8D3BF` | Sage tint, soft fills behind illustrations. |
| `Bloom/Gold` | `#C9A66B` | Reserved accent. Milestones. Subscription confirmation. |
| `Bloom/Ink` | `#2A1E1A` | Headline + body text on Bloom surfaces. Warm near-black. |
| `Bloom/InkSoft` | `#6B5F58` | Secondary text, captions. |

### 4.3 Quiet palette (in-app daily surfaces)

| Token | Hex (light) | Use |
|---|---|---|
| `Quiet/BG` | `systemBackground` | Default screen background. |
| `Quiet/BGSecondary` | `secondarySystemBackground` | Cards, grouped table sections. |
| `Quiet/Label` | `label` | Primary text. |
| `Quiet/LabelSecondary` | `secondaryLabel` | Secondary text. |
| `Quiet/Accent` | `#C58A85` (Rose Deep) | The single brand accent in-app. Tab tint, primary buttons, chart line. |
| `Quiet/AccentSoft` | `#E8B5B0` | Selected states, focus rings. |
| `Quiet/Sage` | `#7E9577` | Positive trend indicator (e.g., shedding decreasing). |
| `Quiet/SageSoft` | `#C8D3BF` | Area fill under recovery curve, milestone chip background. |
| `Quiet/Warning` | `#C9A66B` | Gentle attention (e.g., "missed a week"). Never red. |
| `Quiet/Danger` | `#B5524A` | Reserved for genuinely destructive actions only (delete account). |

### 4.4 Dark mode

- Backgrounds: system dark (`#0E0B0A` warm-shifted by 2%, *not* pure black).
- Accent: `Quiet/Accent` warms to `#D89A95` for adequate contrast.
- Sage greens shift one step toward muted (`#8FA585` → `#9FB295`).
- All Bloom illustrations have hand-built dark variants. **No naive color inversion.**

### 4.5 Color rules

1. **One accent at a time on a screen.** Rose *or* sage, not both, except in charts and the milestone illustration.
2. **No pure red.** No pure blue. Both code "medical" and break the brand. The closest we get is `Quiet/Danger` for genuinely destructive actions.
3. **No pure white.** Always cream-shifted on Bloom; system background on Quiet.
4. **Accessibility floor:** All text ≥ WCAG AA (4.5:1 for body, 3:1 for large). Tested against both palettes in light + dark.
5. **Charts use tonal variation, not categorical color.** Density curve = single rose line on a sage area-fill. Add hue only when adding a second metric.

---

## 5. Typography

### 5.1 Type families

| Family | When | Why |
|---|---|---|
| **SF Pro Text / SF Pro Display** | All in-app surfaces (Mode B / Quiet) | Apple Health–native. Legible. Free. Dynamic Type-aware. |
| **SF Pro Rounded** | Numerics in charts, count badges, trial countdown | Slightly softer. Reads as "wellness" not "finance." |
| **Fraunces** (display, soft optical) | Bloom surfaces only — onboarding hero, paywall headline, App Store screenshots, marketing site | Open-source serif with warm soft-axis. Reads editorial, not luxury. |

**Fallback for Fraunces:** `Georgia` if the bundled font fails to load. Never substitute SF Serif (too cold).

### 5.2 Type ramp (Quiet / in-app)

Scaled from system Dynamic Type. Listed values are at the default size.

| Style | Size | Weight | Tracking | Use |
|---|---|---|---|---|
| `LargeTitle` | 34 | Bold | -0.4 | Screen titles in Today / Timeline. |
| `Title1` | 28 | Semibold | -0.3 | Section heads. |
| `Title2` | 22 | Semibold | -0.2 | Card titles. |
| `Headline` | 17 | Semibold | 0 | Row labels, button text. |
| `Body` | 17 | Regular | 0 | Default body. |
| `Callout` | 16 | Regular | 0 | Reassurance copy under charts. |
| `Subheadline` | 15 | Regular | 0 | Captions in cards. |
| `Footnote` | 13 | Regular | 0 | Helper text, citations. |
| `Caption` | 12 | Regular | 0 | Timestamp on photo cells. |

### 5.3 Type ramp (Bloom / acquisition)

| Style | Family | Size (carousel) | Use |
|---|---|---|---|
| `Bloom/Hero` | Fraunces, soft optical 24, Light | 64 / 88 line | First slide of every TikTok carousel. |
| `Bloom/Title` | Fraunces, soft optical 14, Regular | 32 / 40 line | Section headers in onboarding. |
| `Bloom/Body` | SF Pro Text, Regular | 18 / 26 line | Carousel body copy. |
| `Bloom/Quote` | Fraunces, soft optical 24, Italic | 22 / 30 line | Pulled quotes from real-feeling testimonials. |

### 5.4 Type rules

1. **Never set Fraunces below 18pt.** It softens at large sizes; below 18 it loses its character and looks like a default serif.
2. **Never bold body text.** Use weight only for hierarchy (headlines, buttons).
3. **Tracking:** open headlines slightly (-0.2 to -0.4), keep body at 0. Never letter-space body for "design."
4. **Numerics in charts:** SF Pro Rounded, regular weight, tabular figures.
5. **Always Dynamic Type-aware in-app.** Hard-coded sizes only on launch screen and paywall hero.

---

## 6. Logo, Wordmark, Mark

### 6.1 Wordmark
- **`Petalo`** set in Fraunces (soft optical 24, Light, italic optional).
- Letterforms preserved exactly; never re-typeset in another font.
- Acceptable colors: `Bloom/Ink`, `Bloom/RoseDeep`, `Bloom/Cream` (knockout). Never on a saturated background.
- Minimum size: 64px wide on screen, 1.5cm in print.
- Clear space: ≥ x-height of the wordmark on all sides.

### 6.2 Mark (the petal)
- A single, hand-drawn watercolor petal — closer to a magnolia or peony petal than a rose.
- Used as: app icon focal, splash screen, the recurring motif at section dividers, the "one watercolor flourish" allowed on the post-paywall handoff screen.
- **Never animated as a "mascot character."** It is a decorative motif, not an avatar. (Per concept §6: "no required mascot.")
- May rotate ≤ 8° between uses for a hand-placed feel; never spun, never bouncing.

### 6.3 App icon
- Cream background (`Bloom/Cream`).
- Single watercolor petal centered, slightly off-axis (rotated 6° clockwise) for warmth.
- Petal in `Bloom/DustyRose` washing into `Bloom/Peach` at the tip.
- No wordmark on the icon. The petal alone carries it at App Store thumbnail size.

---

## 7. Illustration & Imagery

### 7.1 Illustration style
- **Watercolor + soft-shape vector hybrid.**
- Loose, hand-painted edges with a faint paper grain. Never crisp vector outlines.
- Palette restricted to the Bloom palette. No introduced hues.
- Subjects: petals, leaves, branches, soft sun, hair shown as flowing soft shapes (never as anatomical detail).
- People when shown: editorial silhouettes, side-on, hair as the focal element, face partial or implied. **No stock-style smiling-mom photography.**

### 7.2 Photography (App Store screenshots, marketing site)
- Natural light, warm white balance.
- Shot on cream / linen / wood / pampas — never on tile, never on white seamless.
- Real postpartum women, full skin-tone range, no glam styling.
- Hair is the subject. Faces optional, often partial.
- **Never:** close-ups of clogged drains, brushes full of hair, or any "shock" imagery. Even though it's the user's reality, it's not our brand surface.

### 7.3 In-app imagery
- Education-module illustrations: simplified watercolor in Bloom palette.
- Empty states: a single petal mark + one sentence of warm copy. Never a generic "nothing here" graphic.
- **User photos are sacred.** They are the retention surface. Display them with a 4–8% cream-shifted background, soft 16pt corner radius, never cropped without consent, never overlaid with brand chrome.

### 7.4 Production pipeline (where the illustrations come from)

Petalo is a solo-founder indie launch shipping ~40 static illustrations + ~5 Lottie animations for v1. A traditional commission for that scope would run $3–10K and weeks of art-direction back-and-forth. We use an **AI-assisted production pipeline** instead, with three hard rules to preserve brand integrity.

#### Three hard rules

1. **The petal mark is hand-locked.** The single watercolor petal that lives in the app icon, splash, and section dividers (§6.2) is the brand atom. It is **never AI-generated.** Drawn or commissioned once, vectorized, owned. Every other illustration in this guide may be AI-assisted; this one is not.
2. **Generate many, ship few.** Default ratio is **30:1** — generate 30 candidates per illustration slot, ship the one that passes the 2am sleep-deprived-mom test (§1). Curate brutally.
3. **One style bible.** A single short document (`style_bible.md` in `/Resources/Illustration/`) holds 6–10 hand-picked reference images and a vocabulary list. Every Midjourney generation uses these as `--sref`. This is what prevents drift over weeks of production.

#### The tools

| Tool | Role | Cost |
|---|---|---|
| **Midjourney** (Standard or Pro) | Primary watercolor illustration generator. Best aesthetic match for the brand. | $30–60/mo |
| **Adobe Firefly** | Used for App Store creative specifically (commercially-trained dataset = cleaner IP posture for the assets Apple scrutinizes most). | included with Adobe CC |
| **After Effects** | Animates Midjourney stills into Lottie-ready compositions; exports to `.json` via Bodymovin / LottieFiles plugin. | $25/mo (Adobe CC) |
| **Recraft** | Optional. Soft-shape vector generator. Used only when Midjourney can't deliver a specific asset (rare; reserve for edge cases). | $0–12/mo |
| **Runway / Luma / Kling** | Optional. Video-AI to animate a Midjourney still when AE keyframing isn't worth the time; the MP4 is converted to Lottie via frame extraction. | $0–15 per asset |
| **LottieFiles** | Conversion + preview of AE → Lottie JSON; in-browser stress-testing. | free at our scope |
| **Photoshop** | Polish step on every Midjourney output before it ships — palette correction, paper-grain matching, crop. | included with Adobe CC |

**Total tooling cost: ~$60/mo** (Midjourney + Adobe CC). Compare to one commissioned illustrator at $50–200 per illustration × 40 illustrations.

#### Prompt & style discipline

The `style_bible.md` is short, ruthless, and the single source of truth for every generation. It contains:

- **The 6–10 reference images** that go into every `--sref`. Hand-picked. Locked.
- **Locked aspect ratios per asset slot:** 1:1 (app icon, empty-state petal), 3:4 (onboarding heroes), 9:16 (TikTok carousel), 16:9 (App Store landscape hero).
- **Vocabulary — words to include:** *watercolor, soft edges, paper grain, botanical, morning light, editorial silhouette, dusty rose, sage, cream, hand-painted, gouache, magnolia, peony.*
- **Vocabulary — words to avoid (use `--no`):** *vibrant, bold, digital, 3D, realistic, photoreal, skin, cartoon, Pixar, Disney, anime, neon, glossy, plastic.*
- **Palette guard:** the Bloom hex codes (§4.2) appear in the prompt; Photoshop pass at the end snaps any drift back to the palette.

#### What we explicitly do NOT generate via AI

- The petal mark (above).
- Real photography for App Store screenshots — we still shoot real postpartum women on cream / linen / wood / pampas (§7.2).
- **Any hair, scalp, or face imagery.** Midjourney and SD lands in the uncanny valley fast on hair, especially fine postpartum hair around a hairline. This is the audience's most sensitive visual surface. §7.1 already calls for hair as "flowing soft shapes (never as anatomical detail)" and faces as "partial or implied" — interpret that literally and never let AI render specifically what the audience is anxious about.
- The watercolor *texture* under the recovery curve — that's a Metal shader (Inferno) computed at runtime, not a baked asset. See Tech Architecture §5.3.

### 7.5 Asset role matrix

Where each piece of art comes from, mapped to the screens that use it.

| Asset | Where it appears | Source | Rationale |
|---|---|---|---|
| Petal mark | App icon, splash, dividers, milestone, paywall flourish | **Hand-locked** | Brand atom (§6.2) |
| App icon (all variants) | App icon set | Derived from petal mark | Derivative, not generated |
| Onboarding hero illustrations | `S-OB-01`, `S-OB-02`, `S-OB-09`, `S-OB-10`, `S-OB-13` | Midjourney → Photoshop polish | Volume + brand fit |
| Onboarding interstitial illustration | `S-OB-08` | Midjourney still → AE → Lottie | Animated |
| Education module illustrations (~12) | `F-EDU` modules | Midjourney → polish | Volume |
| Milestone illustrations (~6) | `S-MS-01` | Midjourney + Lottie animation | Hand-curated |
| Empty-state petals | Empty states across the app | Petal mark derivatives, OR Midjourney variants | Light touch |
| Photo capture angle silhouettes | `S-PH-01` | Hand-drawn vector (or Recraft) | Needs precision, not painterly |
| App Store screenshot hero illustrations | App Store creative (Brand §17.2) | **Adobe Firefly preferred** | Commercial-IP-safe |
| App Store real photography | App Store creative slots 8–9 | Actual photoshoot | Brand §7.2 |
| Marketing site / TikTok carousels | Acquisition surfaces | Midjourney | Volume |
| Recovery-curve watercolor wash | `S-TL-01`, `S-OB-09` | **Inferno Metal shader at runtime** | Not a baked asset |

---

## 8. Iconography

- **System SF Symbols, regular weight, default optical size.** This is intentional — it reinforces Mode B's Apple-Health-native feel.
- One exception: the petal mark (used for splash, icon, and section dividers) is custom.
- Icon color: `Quiet/LabelSecondary` by default; `Quiet/Accent` when active/selected.
- No filled icons except for selected tab bar state.

---

## 9. Motion

### 9.1 Principles
1. **Slow before fast.** Default duration 280–360ms (concept §13.1: comfort over delight).
2. **Ease over spring.** Use `easeInOut` curves; springs only for the photo timeline scrub interaction.
3. **No haptic confetti.** Milestones get a single soft `.success` haptic and a 2-second still illustration — no bouncing, no particle effects.
4. **Reduce Motion is honored.** All non-essential animation collapses to a 120ms cross-fade when the system pref is on.

### 9.2 Specific moments

| Moment | Motion |
|---|---|
| App launch | Fraunces wordmark fades in over 600ms on cream, holds 200ms, fades to Today. No bounce. |
| Tab switch | 200ms cross-fade. No slide. |
| Daily log submission | Card lifts 4pt, soft check appears for 800ms, dismisses. One soft haptic. |
| Photo capture confirmation | Shutter is silent. Captured image fades up over 400ms. No animated flash. |
| Side-by-side photo scrub | Spring (response 0.4, damping 0.85). The one place we use a spring. |
| Milestone reveal | 1.2s gentle bloom — petal scales 0.9 → 1.0 with a soft brightness lift. |
| Paywall reveal | Background warms (Cream → Peach gradient) over 600ms. Headline fades up 300ms after. |

---

## 10. Sound & Haptics

- **No sound effects.** Ever. (Sleep-deprived 2am test.)
- **Haptics, sparingly:**
  - Soft `.success` on first photo of the week.
  - Soft `.success` on a milestone reveal.
  - `.selection` on the daily shed-log scale picker.
  - Nothing else. No `.error`, no `.warning`.

---

## 11. Photo Capture Visual Language

The photo capture experience is the single most important retention surface (concept §4 — "protect ruthlessly"). It deserves its own visual rules.

- **Framing overlay:** sage outline at 40% opacity. Never red. Never an angry shake on misalignment.
- **Guidance copy:** below the frame, calm and specific. *"Center your part along the line."*
- **Re-take:** always one tap, never hidden. The user is in control.
- **Storage cue:** discreet text *"Saved to your iPhone."* on confirmation — anchors the local-first commitment (concept §13.8).
- **Comparison view:** two photos, no chrome between them, swipe-to-scrub. Dates in `Caption` style at the bottom corners. The image is the hero; the UI disappears.

---

## 12. Charts & Data Visualization

Concept §5 calls for "Apple Health–aesthetic, not clinical-dashboard-aesthetic." That means:

- One line, one area-fill per chart by default.
- Line: `Quiet/Accent` (Rose Deep), 2pt stroke.
- Area: `Quiet/SageSoft` at 60% opacity.
- Gridlines: `Quiet/LabelSecondary` at 8% opacity, horizontal only.
- **Always weekly or monthly aggregation. Never daily comparisons.** (Concept §15 R7 — anxiety amplification.)
- Y-axis is unitless or relative ("vs. your week 1") whenever possible. Avoid raw counts.
- **"Calm mode" toggle in Settings hides numerics entirely** — chart becomes a shape, not a number. (Concept §15 R7.)
- No "you vs. average" benchmarks until v2 at earliest. We don't put her on a leaderboard.

---

## 13. Empty States, Errors, Loading

### Empty states
- Single petal mark, centered.
- One warm sentence. *"You'll see your timeline here once you take your first photo."*
- One primary action button.

### Errors
- Take the blame. *"Something on our end."*
- Never expose a stack trace, an HTTP code, or "Oops!"
- Offline banner: `Quiet/Warning` chip at top, *"You're offline — we'll save this when you reconnect."*

### Loading
- Skeleton loaders, never spinners, on Today and Timeline.
- Skeletons use `Quiet/BGSecondary` with a 1.6s shimmer.
- Splash holds for ≤ 800ms. If data isn't ready, drop into Today with skeletons.

---

## 14. Accessibility

Non-negotiable. Postpartum users are sleep-deprived; many one-hand the app with a baby in the other.

- **Dynamic Type** all the way to AX5. Never truncate body copy; never crop a card.
- **VoiceOver** labels on every interactive element. Photo cells include capture date and "tap for comparison view."
- **Reduce Motion** collapses every transition to 120ms cross-fade.
- **Contrast:** ≥ 4.5:1 for body, ≥ 3:1 for large text. Test in light + dark + Increase Contrast.
- **Tap targets:** ≥ 44×44pt always. The shed-log scale buttons are a deliberate 56×56pt.
- **One-handed reach:** all primary actions in the bottom 60% of the screen (especially during onboarding).
- **Reduce Transparency** removes blurs in favor of solid `Quiet/BGSecondary`.

---

## 15. Privacy as a Brand Surface

Per concept §13.8 and §15 R8, **local-first is the brand.** Surface it.

- A small "Saved to your iPhone" line on the photo confirmation screen.
- A Settings → Privacy panel that reads in plain English: *"Your photos live on your iPhone (and your iCloud, if you've enabled it). We never see them. We never sell your data."*
- The marketing site and App Store description carry the same line, verbatim.
- Privacy is a feature. Treat it with the typographic weight of a feature.

---

## 16. Notifications

| Type | Frequency | Tone |
|---|---|---|
| Weekly photo reminder | 1× / week, Sunday morning, user-selectable time | *"Whenever you have a sec — your week 5 photo is ready when you are."* |
| Milestone unlock | At true milestones only (~6 across recovery window) | *"You've passed peak shedding. Want to see?"* |
| Educational drop | Optional. ≤ 1× / week. Off by default. | Warm, specific. Never clickbait. |
| Re-engagement after 14 days inactive | Once. Never repeat. | *"Your timeline is here whenever you want it. No pressure."* |

**Never:** streaks, "you missed a day," push at hours 22:00–07:00, push within 4 hours of an existing in-app session, badge counts on the app icon.

---

## 17. App Store Creative

### 17.1 Listing copy (draft)

> **Petalo: Postpartum Hair Care**
> *Track & Regrow Postpartum Hair*
>
> Postpartum shedding is normal, temporary, and almost always recoverable. Petalo helps you see the timeline, prove the recovery is happening, and act on what's actually in your control.
>
> · Gentle weekly photo tracking, saved to your iPhone
> · A personalized recovery timeline based on your weeks postpartum
> · Honest, evidence-based education — no marketing, no supplements to sell
> · Calm daily shed log, never a streak
>
> Petalo is not a medical app. We don't diagnose, treat, or cure. We help you watch your hair come back.

### 17.2 Screenshots (10 recommended slots)
1. Hero — "Your hair is going to come back." (Bloom mode, watercolor)
2. Personalized timeline preview
3. The photo timeline (the retention anchor — show it second to last? **No — show it second.** It's the product.)
4. Side-by-side comparison
5. Daily shed log (visual scale)
6. Recovery curve (Quiet mode chart)
7. One education module
8. Privacy — "Your photos stay on your iPhone."
9. Real-feeling testimonial pull-quote
10. Trial / pricing card

**Do not show** clogged drains, hair-in-brush imagery, founder face, or any male copy voice.

### 17.3 Icon at thumbnail size
Test the petal icon at 60×60. The petal must read; the cream background must not blow out into the screenshot strip behind it. If it does, deepen the cream by 4%.

---

## 18. Versioning & Governance

- This brand guide is the **source of truth** for visual decisions.
- Changes ≥ a token shift or voice rewrite require a brand-review checkpoint with the founder.
- Before adding any new color, font, or motif: ask "is there an existing token that does this?" The answer should usually be yes.
- Deviations are allowed for the marketing agent on TikTok where platform conventions demand it (e.g., text-on-image carousel norms), but only within the Bloom palette + Fraunces/SF Pro families.

---

## 19. Open items (for the design agent)

These are deliberately deferred. The design agent owns them.

- Final hex calibration of all Bloom and Quiet tokens against printed and on-device proofs.
- Bundling Fraunces (variable font) into the iOS app vs. limiting it to web.
- Final petal mark — at least 3 watercolor explorations before locking. **Not Midjourney** — hand-drawn or commissioned, per §7.4 Rule 1.
- Build the `style_bible.md` (6–10 reference images + vocabulary list) before the first production-quality Midjourney generation. §7.4.
- Education-module illustration set (~12 illustrations needed for v1 content library). Production source: Midjourney → Photoshop polish, per §7.5.
- App icon final, including dark and tinted variants.
- Lottie / SwiftUI motion specs for the milestone bloom.
