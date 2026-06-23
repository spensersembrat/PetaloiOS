# Petalo — Product Concept

> **Audience:** Any specialized agent (engineering, design, content, marketing, ops) starting work on Petalo. Read this first. Then go deep in your domain.
>
> **Status:** Concept locked. Implementation details deferred to specialized agents.
>
> **Last updated:** 2026-05-17

---

## 1. One-Liner

**Petalo is an iOS app that helps postpartum women track, understand, and regrow their hair during the 3–12 month postpartum shedding period — through gentle photo tracking, lightweight daily logging, and warm, evidence-based education.**

---

## 2. The Problem

- An estimated **40–50% of postpartum women experience distressing hair shedding,** with peer-reviewed research finding **up to 91.8% of postpartum women experience some level of shedding** (clinically: postpartum telogen effluvium).[^1][^2][^3]
- The condition typically **begins ~3 months postpartum, peaks at 4–5 months, and resolves by 12 months** for most women without treatment.[^1][^2][^3]
- Most women **don't know it's normal or temporary.** Many silently panic and assume the loss is permanent.
- The recovery window is **predictable**, but no one is showing it to them in a structured, reassuring way.
- Existing solutions fall into three buckets, none of which solve this:
  - **Expensive products** — Nutrafol Women at $88/mo single bottle ($79/mo subscription),[^4] Vegamour GRO Hair Serum at $48/mo,[^5] Olaplex, etc. — sold to a panicked audience with no proof of progress.
  - **Generic hair-tracking apps** — not postpartum-aware, not emotionally warm, gendered male.
  - **Reddit / TikTok / blog posts** — fragmented, anecdotal, no continuity.
- The audience is **emotionally vulnerable, isolated, chronically online, and already spending money** on adjacent products. They are well-primed to pay for a clear, calming, branded solution.

**The opening:** No app currently dominates this niche. First brand to nail the combination of warm aesthetic + tight scope + monetization wins it.

---

## 3. Who It's For

### Primary user
- **US women, ages 25–40, 1–24 months postpartum**, experiencing noticeable hair shedding, thinning, or hairline changes.
- Anxious but not yet in clinical-treatment territory.
- Already spending $30–100/month on hair / skin / wellness products.
- Heavy TikTok and Instagram users, especially carousel and slideshow content.
- Looking for **both data clarity and emotional reassurance** — they want to know "is this normal?" and "is it getting better?"
- Willing to pay for premium, brand-led wellness experiences.

### Secondary user (post-launch expansion path)
- Same demographic experiencing **stress-induced**, **perimenopause-related**, or other **hormonal hair changes** — same emotional pattern, similar product fit.

### Explicitly NOT the audience (at launch)
- Men with androgenetic hair loss (different category, different brand voice, different competition).
- Clinical alopecia patients (medical-grade need, different product).
- Pre-pregnancy hair maintenance.
- General hair care / styling (already a saturated, low-LTV market).

---

## 4. The Core Promise

> "In 6–8 months, your hair will recover. Petalo helps you see the timeline, prove the recovery is happening, and act on what's in your control."

This is the emotional contract. Every product, content, and design decision should reinforce one of three pillars:

1. **Reassurance** — "this is normal, this is temporary, you are not alone." *(Sets the initial trust.)*
2. **Evidence** — "here is your data, here is what's improving." *(Sustains the relationship.)*
3. **Agency** — "here are the few things in your control that actually matter." *(Gives meaning to daily use.)*

### Critical retention insight

Reassurance is what *gets* a user to subscribe. **Evidence is what keeps them using the app once anxiety dissipates.** The biggest structural retention risk in this category is that once a user emotionally internalizes "this is normal and temporary," she no longer feels she needs the app. Petalo must therefore convert anxious users into curious users — they stay engaged because watching their photo timeline tells a *visible story* of recovery, not because they're still afraid.

**Design implication:** Every daily / weekly interaction should produce a small, tangible data artifact the user can look back on. The photo timeline is the single most important retention surface — protect it ruthlessly.

---

## 5. What the User Actually Does

This section describes the **user-facing experience** at a high level. Specialized agents will define exact flows, screens, and implementation.

### Onboarding (one-time, ~3–5 minutes)
- Quiz: weeks since birth, contributing factors (breastfeeding, prior thyroid issues, stress level, sleep), baseline self-assessment, hair texture / type.
- Personalized timeline: "Based on month 4 postpartum, you're approaching peak shedding. Most women in your situation see stabilization by week X and visible regrowth by week Y."
- First photo capture, with a gentle guided framing experience.
- Paywall.

### Daily habit (lightweight, <30 seconds)
- Visual shed-log entry (drain catch / brush check) using a simple visual scale — **never asks the user to count individual hairs.**
- Optional one-tap mood / stress / sleep markers.

### Weekly habit (~1 minute)
- Guided photo capture (front, hairline, part, optional sides) with consistent framing prompts.
- Optional reflection / journaling prompt.

### Periodic moments
- Side-by-side photo comparisons across the recovery curve.
- "Stage of recovery" milestones — celebrated, calmly.
- Density / coverage tracking visualized as gentle line charts and area fills (Apple Health–aesthetic, not clinical-dashboard-aesthetic).

### Always-available
- Bite-sized illustrated education on what's happening (hormones, telogen phase, recovery biology).
- Honest, evidence-based guidance on what actually helps (sleep, iron, vitamin D, scalp care, stress reduction) vs. what's marketing noise.
- Clear escalation guidance — when to see a dermatologist, what to ask, what red flags warrant a visit.

---

## 6. Brand Identity (High Level)

### Naming
- **Product name:** Petalo
- **App Store listing name:** `Petalo: Postpartum Hair Care`
- **App Store subtitle:** `Track & Regrow Postpartum Hair`
- **Primary social handle:** `@petaloapp` (TikTok, Instagram)
- **Domain:** TBD — `petaloapp.io` or `petalo.co` pending verification

### Brand voice
- **Warm. Calm. Expert-friend.** Not clinical. Not infantilizing. Never alarmist.
- Default tone: a knowledgeable older sister who has been through this. Reassuring without being saccharine. Honest without being scary.
- **Do say:** "You're not crazy. This is normal. Here's what's happening."
- **Do not say:** "Don't worry, mama!" (infantilizing) / "Severe shedding could indicate…" (alarmist) / "Boost your hair with our science-backed…" (marketing-speak).

### Visual identity
- **Acquisition surfaces** (TikTok, App Store screenshots, onboarding, paywall): **warm, illustrated, feminine, botanical.** Watercolor / soft-shape illustration style. Carousel-native.
- **In-app daily-use surfaces** (logging, charts, settings): **Apple Health–native.** Clean, system typography, system backgrounds, gentle motion, color used sparingly for accents.
- Two modes, one product. The acquisition aesthetic seduces; the in-app aesthetic gets out of the way.

### Color sensibility
- Soft, warm, hopeful palette — morning light, dusty rose, sage, cream, muted gold.
- **Avoid:** pink overload (Barbie-coded), clinical white-and-blue (medical-coded), neon (Gen-Z-coded).
- Specific palette tokens TBD by design agent.

### Mascot / character
- **Recommendation: no required mascot.**
- Use **botanical / nature metaphors** instead — petals, plants, growth cycles. This keeps the brand emotionally resonant without locking it to one character.
- Design agent has discretion to add a soft visual motif (e.g., a recurring "Petalo flower") if it strengthens recognition, but it should never be the user's progress avatar.

---

## 7. Business Model

- **Subscription only.**
- **Hard paywall** after the onboarding quiz (exact moment TBD: post-quiz vs. post-first-photo, to be A/B tested).
- **3-day free trial → annual primary.**
- **Annual is the focus** because the postpartum window is structurally 6–12 months. Weekly and monthly tiers exist as decoys / paywall psychology, not as the LTV driver.
- **No free tier.** No ads. No data selling.
- **No commerce or supplement affiliate revenue** at launch. This may be revisited post-validation, but it would compromise the brand's "trusted expert friend" positioning and is explicitly off the table for v1.
- Exact pricing TBD by business / pricing agent.

---

## 8. Acquisition Model (High Level)

This section is intentionally **brief**. Detailed playbook is owned by the marketing agent.

- **TikTok-led, organic, faceless content.** The `#postpartum` hashtag on TikTok has 774K+ posts and 16.9B+ cumulative views — heavily-engaged niche with strong viral surface area.[^10]
- Primary content formats: **carousel slideshows** and **before/after** posts, with **feminine illustration** as the core visual language.
- **Two TikTok accounts run in parallel for the first 2–3 weeks** to test angle / voice variants. After clear winner emerges, consolidate to one.
- Cross-post to Instagram (carousel, Reels).
- **$0 paid acquisition** for the first 12 weeks. Pure organic test.
- **12-week validation window.** Marketing agent owns the detailed content calendar, angle testing, and weekly performance review.

---

## 9. Success Metrics (Targets)

### Why MRR (not ARR) is the headline metric

Petalo runs annual-first pricing, which creates a real disconnect between cash flow and SaaS-standard metrics:

- An annual subscriber at $79/yr puts ~$67 in the bank on day 1 (after Apple's 15% small-developer cut), but contributes only **$6.58/month MRR**.
- ARR (= MRR × 12) is misleading for Petalo specifically because the postpartum window is structurally non-renewing — most customers won't be there in year 2. Quoting "ARR" implies recurrence that doesn't exist.
- **MRR is therefore the right operational metric**, but tracked alongside **cash collected (post-Apple-cut)** so the founder isn't blind to actual bank reality.

### Three-metric dashboard

Track these three numbers weekly:

| Metric | What it measures | Why it matters |
|---|---|---|
| **New paying subscribers / week** | Leading indicator of growth | Most directly tied to TikTok performance. First signal to move. |
| **MRR run-rate** | Standard benchmark | The headline number. Comparable to other indie founders. |
| **Net cash collected (post-Apple)** | Actual operational reality | Annual-first means cash ≠ MRR. This is what funds operations. |

Avoid tracking ARR as a primary metric. It overstates the renewal reality of this niche.

### 12-week tiered outcomes

The 12-week test is the first major decision point. Outcomes ladder as follows:

| Outcome at week 12 | Annual subs needed (@$79/yr) | Decision |
|---|---|---|
| **< $500 MRR** | < 76 | **Kill** — funnel is broken or audience doesn't pay |
| **$500 – $2K MRR** | 76 – 304 | **Pivot** — investigate paywall, onboarding, or content angle. Worth 12 more weeks. |
| **$2K – $5K MRR** | 304 – 760 | **Continue** — real traction. Double down on the working content engine. |
| **$5K – $10K MRR** | 760 – 1,520 | **Strong success** — scale aggressively, consider freelance help |
| **$10K+ MRR** | 1,520+ | **Top-tier breakout** — top ~10% of indie launches. Hire help, expand category. |

**$10K MRR by week 12 is the stretch target**, not the kill threshold. Hitting it places Petalo in the top decile of indie iOS launches. Use it for motivation, not as a binary pass/fail.

### 6-month target
- **$10–20K MRR** assuming category-fit signal at week 12.

### 12-month target
- **$30–80K MRR** (realistic ceiling for the niche given LTV math; see §15 R1).
- Beyond this, growth requires category expansion (perimenopause, stress-induced, general women's hair changes).

### Quality metrics
- D7 retention > 25%
- D35 paid conversion > 2%
- 7-day photo capture compliance > 40% (aspirational — see §15 R6; lower compliance is acceptable because annual-first captures revenue upfront)
- Refund rate < 12% (above this, Apple suppresses search ranking)

---

## 10. What Petalo IS NOT

This list exists to prevent scope creep across all agents.

- ❌ Not a general-purpose women's wellness app.
- ❌ Not a community, forum, or social network. No UGC, no comments, no DMs at launch.
- ❌ Not a hair product marketplace or affiliate platform.
- ❌ Not a clinical or medical app. No diagnoses. No telehealth. No doctor matchmaking.
- ❌ Not AI-led. AI may quietly assist with insights or trend detection in later versions, but it is never the headline feature and is never required for the core experience to function.
- ❌ Not a tracker for non-postpartum hair loss (at launch).
- ❌ Not free or freemium.
- ❌ Not Android-first. iOS only for at least 12 months.
- ❌ Not a habit tracker / streak app. Daily compliance is encouraged warmly, never gamified or shame-coded.

---

## 11. Competitive Landscape

### Direct competitors
- **MMARA: Your Hair Coach**[^6] — Three sister co-founders (Crystal Kwentoh, Onyi Chukwuma, Obi Chukwuma), well-storied origin. Recognized by accelerator / fellowship programs (Fearless Fund Venture Ready Program, Chloe Capital Founder Fellowship, Madame CJ Walker Institute PACE Bootcamp) but **no confirmed VC funding.**[^7] App is currently **free** ("free for a limited time" — pre-monetization).[^7][^8] Broad women's-hair-as-health-signal positioning. 2 reviews after ~2 years. Slow execution.
- **RiseCare: Postpartum Hair Loss**[^9] — Solo developer. Just shipped. Postpartum-focused (good niche). Monetizing at $19.99/yr or $4.99/wk.[^9] **Zero reviews.** Generic clinical brand voice. No visible TikTok presence.

### Indirect competitors
- General hair-tracking apps (Tresslog, etc.) — mostly gendered male, not postpartum-aware.
- Postpartum wellness apps (Expectful, Mahmee) — broader scope, do not focus on hair.
- Hair-loss product brands (Nutrafol, Vegamour, OUAI) — sell products, not tracking.

### Competitive read
- **The niche is unwon.** Both direct competitors have effectively zero traction in the App Store (combined: 2 reviews).
- **Neither has solved the brand + content engine combination.** MMARA has founder-credibility but no monetization or content engine. RiseCare has monetization but no brand, no content, no community.
- **Window:** 6–12 months before the field meaningfully consolidates.

---

## 12. Validation & Kill Criteria

Aligned to the tiered outcomes in §9. Check-in milestones at weeks 4, 8, and 12.

### Continue if (by week 12)
- **≥ $500 MRR** (~76 annual subscribers), AND
- ≥1 TikTok post > 100K views, AND
- Install-to-paid conversion ≥ 2%, AND
- Clear product-content fit signal (consistent above-baseline post performance)

### Pivot if
- Posts performing on TikTok but install rate < 2% of views, OR
- Installs happening but D7 paid conversion < 1%, OR
- $500 – $2K MRR but no breakout posts
- **Suggested fix:** paywall, onboarding, App Store creative, or content angle — not the underlying concept

### Kill if
- < $500 MRR at week 12, AND
- No post above 50K views for 12 consecutive weeks, AND
- Total installs < 100 across both accounts
- No emerging signal of any kind in either account variant

### Intermediate check-ins

These are non-negotiable pre-committed review moments. Do not move goalposts.

| Week | What to look for | Action if failing |
|---|---|---|
| **Week 4** | Posting cadence sustained, content buffer holding, ≥1 post > 10K views | Tighten content workflow; do not pivot |
| **Week 8** | At least one account showing emerging trend (any post > 30K views), ≥10 paying subs | Choose winning account, consolidate; investigate paywall conversion |
| **Week 12** | Final tier decision per §9 (Kill / Pivot / Continue / Strong / Breakout) | Execute the decision the table dictates |

---

## 13. Cross-Cutting Principles (Apply Everywhere)

1. **Postpartum vulnerability is the design constraint.** Every interaction should pass a "would a sleep-deprived new mom at 2am find this comforting or stressful?" test. Default to comfort.
2. **Lightweight inputs, rich outputs.** The user should spend < 1 minute/day in the app and feel they got 10 minutes of value.
3. **Calm over engagement.** No streaks, no shame, no aggressive notifications. We are building trust, not retention-hacking.
4. **Evidence over reassurance.** Reassurance gets users to subscribe. Visible evidence (photo timeline, density trends, recovery-stage progression) is what keeps them using the app once anxiety fades. Reassurance dissolves the need; evidence sustains the relationship.
5. **Real data, not vibes.** Photo progression and shed trends should be the emotional payoff — actual evidence the user is recovering, presented gently. Smooth comparisons algorithmically (weekly/monthly, never day-to-day) to prevent anxiety amplification.
6. **Honest about the medicine.** We tell users which interventions are supported by evidence and which are marketing. We do not sell, and we do not pretend.
7. **Brand-first, not feature-first.** Every screen, copy line, and motion should reinforce the "Petalo" feeling — soft, hopeful, evidence-based, expert-friend.
8. **Local-first data.** User photos and personal data live on-device (or in the user's own iCloud) only. Petalo does not operate a cloud photo store. This is both a privacy commitment and an explicit risk-management decision — see §17.

---

## 14. Open Decisions (Owned by Specialized Agents)

| Decision | Owner |
|---|---|
| Exact MVP feature scope and screen flows | Engineering / product agent |
| Visual design system, color tokens, type ramp, illustration style guide | Design agent |
| Mascot / motif decision (recommendation: motif, no mascot) | Design agent |
| Exact pricing tiers, paywall position A/B tests | Business / pricing agent |
| Detailed content calendar, angle testing, account split | Marketing / content agent |
| Educational content library (modules, scripts, illustrations) | Content agent |
| App Store keywords, screenshot composition, App Store creative | ASO agent |
| Photo capture guidance UX, density measurement methodology | Product / engineering agent |

---

## 15. Risks & Mitigations Acknowledged

This section documents risks that have been **surfaced, discussed, and resolved** during concept formation. Downstream agents should treat these decisions as locked. Re-opening them requires explicit founder approval.

| # | Risk | Decision / Mitigation |
|---|---|---|
| R1 | **Time-bounded LTV** — postpartum hair loss resolves in 6–12 months, capping per-customer lifetime at ~9 months. Realistic MRR ceiling: $30–80K. | **Accepted for v1.** Goal is $10K MRR by week 12. Category expansion (perimenopause, stress-induced, general hormonal hair changes) is a year-2 problem, not a launch problem. |
| R2 | **Reassurance dissolves the need** — once users learn the shedding is normal and temporary, they no longer feel the app is necessary. | **Mitigated via design.** Pivot the daily experience from reassurance-led to evidence-led (see §4 and §13.4). Photo timeline becomes the retention anchor. |
| R3 | **Founder identity in a women's vulnerability niche** — male founder building postpartum app carries optics risk at scale. | **Mitigated via faceless brand + visible female collaborators.** Founder will never appear on TikTok, Instagram, the website, or in PR. By month 3, at least one named female advisor (postpartum doula, RN, dermatologist, or PPD-experienced therapist) must be visibly credited on the Petalo website and in selected educational content. Private consulting is not sufficient — visibility is the mitigation. |
| R4 | **Competitive — MMARA** — 2 years in market with three women-of-color co-founders, accelerator recognition, free product. | **Risk dialed down after re-analysis.** 2 years × 2 reviews = stagnant traction. Accelerator programs typically come with $10K–50K grants, not seed rounds. No evidence of imminent commercialization or VC funding. Treated as a low-velocity competitor, not a near-term threat. |
| R5 | **App Store / FTC medical-claim risk** — postpartum hair tracking + photo upload could be classified as medical. | **Precedent confirmed.** RiseCare: Postpartum Hair Loss is already approved on the App Store with the same shape (photo upload + paywall + postpartum focus). Copy RiseCare's disclaimer language. Avoid "regrow / treat / cure / boost" in all App Store creative and TikTok content. |
| R6 | **Photo capture compliance drops over time** (~15–20% by week 12). | **Mitigated structurally via annual subscription.** Annual-first pricing captures 12 months of revenue at signup; compliance becomes a retention/experience metric, not a revenue metric. UX must be friendly to "set it and forget it" users who pay annually but log inconsistently. |
| R7 | **Comparison spiral / anxiety amplification** — comparing hair photos over time can worsen body-dysmorphia-adjacent distress for some users. | **Mitigated via language, framing, and algorithmic smoothing.** Never show day-to-day comparisons. Always show weekly or monthly summaries with reassuring context. Consider a "calm mode" that hides numerics. Include screening prompts in onboarding to refer users with active PPD/PPA toward professional resources. |
| R8 | **Photo privacy / breach exposure** — storing scalp photos of vulnerable women is high-liability if hacked. | **Mitigated via local-first data architecture.** Photos and personal data live on-device or in the user's own iCloud; Petalo does not operate a cloud photo store. No central server holds user photos. This is the privacy commitment AND the breach-risk mitigation. |
| R9 | **Content production burnout** — 168–252 TikTok posts over 12 weeks is high-volume for a solo founder. | **Mitigated via pre-launch content banking.** Marketing agent must bank ≥ 4 weeks of carousel content before posting day 1. Use batched production days. Accept lower-quality posts. Never break the posting cadence for >3 days. |
| R10 | **iOS-only excludes ~40% of US-mom market.** | **Accepted for v1.** Native SwiftUI gives the Apple Health–native in-app aesthetic that is a core differentiator from RiseCare and MMARA. Flutter would compromise this. Android port deferred to month 9–12, conditional on traction. |
| R11 | **Pricing compression vs. Nutrafol** — users may choose between Nutrafol ($88/mo) and Petalo. | **Mitigated via positioning.** Petalo is the *proof* that Nutrafol/Vegamour spending is working — not a competitor to it. Marketing copy frames the relationship as complement. |
| R12 | **TikTok platform risk** — algorithm volatility, sensitive-content flags, US TikTok ban risk. | **Mitigated via multi-platform mirroring.** All carousel and before/after content cross-posted to Instagram Reels and Pinterest from day 1. Email list capture from launch. |
| R13 | **Legal / liability exposure** as a solo founder. | **Mitigated via business hygiene.** LLC formation and a $500–1,000/yr business liability insurance policy in place before first download. App-attorney consultation ($200) before App Store submission. |
| R14 | **Founder pivot history risk** — Petalo is the third pivot in this exploration phase. | **Mitigated via pre-commitment.** 12-week minimum commitment to Petalo. Niche-research / "what else could I build" exploration is off-limits until week 12. Hard kill/continue review only at weeks 4, 8, and 12 against pre-written metrics. |

## 16. North Star

> Six months from launch, a postpartum woman opens Petalo, swipes through her photo timeline, watches her hair come back week by week, and feels — for the first time since giving birth — like she's getting herself back.
>
> Everything we build serves that moment.

---

## 17. Sources

[^1]: Cleveland Clinic — *Postpartum Hair Loss: Causes, Treatment & What to Expect.* Onset ~3 months postpartum, shedding phase < 6 months, full recovery by ~12 months. <https://my.clevelandclinic.org/health/diseases/23297-postpartum-hair-loss>

[^2]: American Academy of Dermatology — *Hair loss in new moms.* Postpartum shedding is excessive shedding (not true hair loss) caused by dropping estrogen levels after delivery; most women return to normal hair thickness by one year postpartum. <https://www.aad.org/public/diseases/hair-loss/insider/new-moms>

[^3]: Maeda et al. (2024) — *Investigation of exacerbating factors for postpartum hair loss: a questionnaire-based cross-sectional study.* PubMed. Survey of 331 postpartum women: 91.8% reported postpartum hair shedding; onset average 2.9 months postpartum, peak 4–5 months, regrowth by 8–12 months. <https://pubmed.ncbi.nlm.nih.gov/38323220/>

[^4]: Nutrafol — *Nutrafol Women (Core).* $88/month single bottle, $79/month with 1-month subscription, $75/month with 3-month subscription, $70/month with 6-month subscription. <https://nutrafol.com/women/core/>

[^5]: Vegamour — *Vegamour vs Nutrafol.* GRO Hair Serum at $48/month. <https://vegamour.com/pages/vegamour-vs-nutrafol>

[^6]: MMARA — *Company website.* <https://themmara.com/>

[^7]: The New School Impact Entrepreneurship blog (December 2025) — *MMARA: The HealthTech Startup Helping Women Take Control of Hair Loss and Wellness.* Founder names, accelerator / fellowship recognition list, app currently free. <https://blogs.newschool.edu/tnschangemakers/2025/12/mmara-the-healthtech-startup-helping-women-take-control-of-hair-loss-and-wellness/>

[^8]: MMARA — *App Store listing.* <https://apps.apple.com/us/app/mmara-your-hair-coach/id6477903404>

[^9]: RiseCare — *App Store listing.* RiseCare: Postpartum Hair Loss, $19.99/year or $4.99/week. <https://apps.apple.com/us/app/risecare-postpartum-hair-loss/id6758857676>

[^10]: TikTokHashtags.com — *#postpartum hashtag analytics.* 774.2K+ posts, 16.9B+ cumulative views. <https://ns2.tiktokhashtags.com/hashtag/postpartum/>

### Additional clinical references (not cited inline but useful for content agents)

- StatPearls / NCBI Bookshelf — *Telogen Effluvium.* Clinical reference for the underlying mechanism. Acute telogen effluvium resolves in 95% of cases. <https://www.ncbi.nlm.nih.gov/sites/books/NBK430848/>
- University of Utah Health — *The Scoop on Postpartum Hair Loss.* <https://healthcare.utah.edu/healthfeed/2022/10/scoop-postpartum-hair-loss-why-it-occurs-and-how-cope>
