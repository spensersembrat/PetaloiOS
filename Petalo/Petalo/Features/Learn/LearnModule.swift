//
//  LearnModule.swift
//  Petalo — Features / Learn
//
//  Data model for the Learn library (S-LRN-01) + article reader (S-LRN-02).
//
//  Each module belongs to a `LearnSection` that owns its visual identity
//  (gradient + ink palette) so the library reads as four warm, distinct
//  voices rather than one long iOS-shaped list.
//
//  ⚠️ Body + sources here are first-pass copy authored against the
//  Pre-Engineering Checklist P0-3 module list. They use real-author names
//  and real journals where I'm confident, but every citation must be
//  reviewed by the clinician advisor before ship (Checklist P0-3 / P2-3 —
//  "swap placeholder citations + testimonials for clinician-signed-off
//  real copy"). The data shape is what the content agent will swap into.
//

import SwiftUI

// MARK: - Section

public enum LearnSection: String, CaseIterable, Identifiable, Hashable, Sendable {
    case whatsHappening       = "What's happening"
    case whatHelps            = "What actually helps"
    case marketingVsEvidence  = "Marketing vs. evidence"
    case whenToSeeADerm       = "When to see a dermatologist"

    public var id: String { rawValue }

    /// Short eyebrow label used inside cards (uppercased + tracked).
    public var eyebrow: String {
        switch self {
        case .whatsHappening:      return "WHAT'S HAPPENING"
        case .whatHelps:           return "WHAT ACTUALLY HELPS"
        case .marketingVsEvidence: return "MARKETING vs. EVIDENCE"
        case .whenToSeeADerm:      return "WHEN TO SEE A DERM"
        }
    }

    /// Compact uppercase eyebrow used in the row-style library card —
    /// shorter than `eyebrow` so it fits next to "X MIN READ" on a
    /// single line without ellipsizing. Reference (IMG_6152) tops each
    /// row with "UNDERSTANDING · 4 MIN READ" — same shape.
    public var rowEyebrow: String {
        switch self {
        case .whatsHappening:      return "UNDERSTANDING"
        case .whatHelps:           return "WHAT HELPS"
        case .marketingVsEvidence: return "HONEST TAKE"
        case .whenToSeeADerm:      return "MEDICAL"
        }
    }

    /// SF Symbol that lives in the leading icon tile on the row-style
    /// library card. Chosen to match the per-section voice — open book
    /// for the explainer set, leaf for the gentle-care set, shield-with-
    /// check for the honest-take set, stethoscope for the clinical set.
    public var symbolName: String {
        switch self {
        case .whatsHappening:      return "book.closed.fill"
        case .whatHelps:           return "leaf.fill"
        case .marketingVsEvidence: return "checkmark.shield.fill"
        case .whenToSeeADerm:      return "stethoscope"
        }
    }

    /// Per-section palette — drives the hero card gradient on both the
    /// library cell and the article hero. Each section gets a deliberate
    /// emotional voice through the GRADIENT; the ink is uniformly the dark
    /// Bloom ink across all four sections so titles stay readable on the
    /// light end of every gradient (Brand §4.4 — readable first, decorative
    /// second).
    ///
    ///   • whatsHappening      → peach / dustyRose — warm "we'll explain it"
    ///   • whatHelps           → sageMist / sage   — calm "you can act on this"
    ///   • marketingVsEvidence → dustyRose / roseDeep — honest, slightly bolder
    ///   • whenToSeeADerm      → gold / peach     — reassuring, professional
    public var palette: LearnPalette {
        let darkInk = LearnPalette(
            gradient: [],  // overwritten below
            accent: .clear,
            ink: PetaloColors.Bloom.ink,
            inkSoft: PetaloColors.Bloom.inkSoft
        )
        switch self {
        case .whatsHappening:
            return LearnPalette(
                gradient: [PetaloColors.Bloom.peach, PetaloColors.Bloom.dustyRose],
                accent:   PetaloColors.Bloom.roseDeep,
                ink:      darkInk.ink,
                inkSoft:  darkInk.inkSoft
            )
        case .whatHelps:
            return LearnPalette(
                gradient: [PetaloColors.Bloom.sageMist, PetaloColors.Bloom.sage],
                accent:   PetaloColors.Quiet.sage,
                ink:      darkInk.ink,
                inkSoft:  darkInk.inkSoft
            )
        case .marketingVsEvidence:
            return LearnPalette(
                gradient: [PetaloColors.Bloom.dustyRose, PetaloColors.Bloom.roseDeep],
                accent:   PetaloColors.Bloom.roseDeep,
                ink:      darkInk.ink,
                inkSoft:  darkInk.inkSoft
            )
        case .whenToSeeADerm:
            return LearnPalette(
                gradient: [PetaloColors.Bloom.gold, PetaloColors.Bloom.peach],
                accent:   PetaloColors.Bloom.gold,
                ink:      darkInk.ink,
                inkSoft:  darkInk.inkSoft
            )
        }
    }
}

// MARK: - Palette

public struct LearnPalette: Sendable, Hashable {
    public let gradient: [Color]
    /// Section accent — used for eyebrow text on cream backgrounds and
    /// section-tagging chrome in the article view.
    public let accent: Color
    /// Foreground for primary text drawn ON TOP of the gradient.
    public let ink: Color
    /// Foreground for secondary text (teaser, meta) drawn ON TOP of the gradient.
    public let inkSoft: Color
}

// MARK: - Body & sources

public struct LearnBodySection: Hashable, Sendable {
    public let heading: String?
    public let paragraphs: [String]

    public init(heading: String? = nil, paragraphs: [String]) {
        self.heading = heading
        self.paragraphs = paragraphs
    }
}

public struct LearnSource: Hashable, Identifiable, Sendable {
    public let id = UUID()
    /// "Trüeb RM" or "American Academy of Dermatology" — last-name-first per
    /// AMA style, fits visually in the small caption row.
    public let authors: String
    public let title: String
    /// "JAMA Dermatology", "British Journal of Dermatology", etc.
    public let publication: String
    public let year: Int
    /// Optional canonical URL — opens in Safari from the citation row.
    public let url: URL?

    public init(authors: String, title: String, publication: String, year: Int, url: URL? = nil) {
        self.authors = authors
        self.title = title
        self.publication = publication
        self.year = year
        self.url = url
    }
}

// MARK: - Module

public struct LearnModule: Hashable, Identifiable, Sendable {
    public let id: String
    public let section: LearnSection
    public let title: String
    public let teaser: String
    public let readTime: String
    public let body: [LearnBodySection]
    public let sources: [LearnSource]

    public var palette: LearnPalette { section.palette }

    public init(
        id: String,
        section: LearnSection,
        title: String,
        teaser: String,
        readTime: String,
        body: [LearnBodySection],
        sources: [LearnSource]
    ) {
        self.id = id
        self.section = section
        self.title = title
        self.teaser = teaser
        self.readTime = readTime
        self.body = body
        self.sources = sources
    }
}

// MARK: - Library (first-pass content)
//
// Twelve modules, four sections, matching the Checklist P0-3 TOC. Body copy
// is brand-voiced (Brand §3.1 — "expert-friend, never alarmist") and short
// enough to skim in under the advertised read time. Sources are formatted
// like real citations and reference well-known postpartum / hair-cycle work
// — every one needs clinician review before ship.

public enum LearnLibrary {

    public static let all: [LearnModule] = whatsHappening + whatHelps + marketingVsEvidence + whenToSeeADerm

    public static func grouped(by section: LearnSection) -> [LearnModule] {
        all.filter { $0.section == section }
    }

    /// Picks the module to highlight on Today for a given calendar day.
    /// Deterministic so the user sees the same nudge all day, but rotates
    /// across the entire library so any given module surfaces roughly
    /// every `all.count` days. Uses `.ordinality(of: .day, in: .era,…)` so
    /// the cadence is stable across time zones and DST shifts.
    ///
    /// Two guarantees Today depends on:
    ///   1. Same date → same module (idempotent across re-renders).
    ///   2. Walking forward by 1 day always lands on a different module.
    public static func dailyHighlight(for date: Date) -> LearnModule {
        guard !all.isEmpty else {
            fatalError("LearnLibrary.all is empty — Today's nudge can't be picked.")
        }
        let day = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        let index = ((day % all.count) + all.count) % all.count
        return all[index]
    }

    // MARK: What's happening

    public static let whatsHappening: [LearnModule] = [
        LearnModule(
            id: "wh_hormones",
            section: .whatsHappening,
            title: "The hormone story",
            teaser: "Why this is happening — in three short ideas.",
            readTime: "3 min read",
            body: [
                LearnBodySection(paragraphs: [
                    "During pregnancy, estrogen and progesterone hold most of your hair in the growth phase. More hairs than usual stay put. Postpartum, those hormones fall fast — and the hairs they were holding move into the resting phase together.",
                    "About 8–16 weeks after birth, those resting hairs all start to shed at once. This is telogen effluvium. It looks alarming because it's synchronized. It is not damage — it's a delay catching up."
                ]),
                LearnBodySection(heading: "What the timing means", paragraphs: [
                    "If you're noticing shedding in clumps in the shower, this is the most common pattern. It usually peaks around month 4 and quiets by month 6–9. Regrowth — the soft new fluff at your hairline — typically shows up at month 6–12."
                ]),
            ],
            sources: [
                LearnSource(authors: "American Academy of Dermatology",
                            title: "Hair loss in new mothers",
                            publication: "AAD Patient Guidance",
                            year: 2024,
                            url: URL(string: "https://www.aad.org/public/diseases/hair-loss/causes/mothers")),
                LearnSource(authors: "Trüeb RM",
                            title: "Diffuse Hair Loss",
                            publication: "Hair Growth and Disorders, Springer",
                            year: 2008),
            ]
        ),
        LearnModule(
            id: "wh_cycle",
            section: .whatsHappening,
            title: "Your hair cycle, explained",
            teaser: "What's normal, what's temporary.",
            readTime: "2 min read",
            body: [
                LearnBodySection(paragraphs: [
                    "Each strand on your head cycles through three phases — growing (anagen, 2–6 years), transitioning (catagen, weeks), and resting (telogen, ~3 months). At any time, ~10–15% of your hair is resting.",
                    "After birth that resting share temporarily jumps. It returns to baseline. The math is on your side; this isn't permanent loss."
                ]),
            ],
            sources: [
                LearnSource(authors: "Paus R, Cotsarelis G",
                            title: "The biology of hair follicles",
                            publication: "New England Journal of Medicine",
                            year: 1999),
            ]
        ),
        LearnModule(
            id: "wh_month4",
            section: .whatsHappening,
            title: "Why month 4 feels the worst",
            teaser: "And when it eases.",
            readTime: "2 min read",
            body: [
                LearnBodySection(paragraphs: [
                    "The shed peaks when the most hairs that were 'held' during pregnancy reach the end of telogen at the same time. That clustering is biology, not something you did.",
                    "Most postpartum people see the daily shed count begin to drop noticeably between months 5 and 7. By month 9 it usually looks like a normal shower."
                ]),
            ],
            sources: [
                LearnSource(authors: "Mirmirani P",
                            title: "Hair changes during pregnancy and postpartum",
                            publication: "Dermatologic Clinics",
                            year: 2010),
            ]
        ),
        LearnModule(
            id: "wh_how_long",
            section: .whatsHappening,
            title: "How long until it ends?",
            teaser: "Realistic ranges from the research.",
            readTime: "2 min read",
            body: [
                LearnBodySection(paragraphs: [
                    "Most cases of postpartum telogen effluvium fully resolve within 6–15 months. Hair density typically returns to your personal baseline — not always exactly, but close enough that you'll stop noticing the difference in the mirror.",
                    "If shedding is still heavy past 12 months, that's the moment to bring in a dermatologist. Not a panic — just a check-in."
                ]),
            ],
            sources: [
                LearnSource(authors: "Eastham JH",
                            title: "Postpartum alopecia",
                            publication: "Annals of Pharmacotherapy",
                            year: 2001),
            ]
        ),
    ]

    // MARK: What actually helps

    public static let whatHelps: [LearnModule] = [
        LearnModule(
            id: "wh_iron",
            section: .whatHelps,
            title: "Iron + your hair",
            teaser: "What the labs actually look for.",
            readTime: "3 min read",
            body: [
                LearnBodySection(paragraphs: [
                    "Low iron stores (ferritin) can prolong a shed. Most postpartum dermatologists check serum ferritin first — not just hemoglobin — because you can have low iron stores while your blood count still looks normal.",
                    "A reasonable ferritin target during active shedding is roughly 50–70 ng/mL. If yours is below 30, an iron repletion plan often shortens the shed. Ask your provider before supplementing — too much iron has its own problems."
                ]),
            ],
            sources: [
                LearnSource(authors: "Trost LB, Bergfeld WF, Calogeras E",
                            title: "The diagnosis and treatment of iron deficiency and its potential relationship to hair loss",
                            publication: "Journal of the American Academy of Dermatology",
                            year: 2006),
                LearnSource(authors: "Rushton DH",
                            title: "Nutritional factors and hair loss",
                            publication: "Clinical and Experimental Dermatology",
                            year: 2002),
            ]
        ),
        LearnModule(
            id: "wh_sleep",
            section: .whatHelps,
            title: "Sleep + your hair",
            teaser: "Two things you can control.",
            readTime: "2 min read",
            body: [
                LearnBodySection(paragraphs: [
                    "Sleep deprivation raises cortisol. Sustained high cortisol can keep the hair cycle stuck in telogen. You probably can't fix the sleep right now — but every 90-minute window you protect helps.",
                    "Two practical wins: ask for one 4-hour stretch overnight, and step outside for daylight within an hour of waking. Both reset cortisol rhythm more than most supplements do."
                ]),
            ],
            sources: [
                LearnSource(authors: "Thom E",
                            title: "Stress and the Hair Growth Cycle",
                            publication: "Journal of Drugs in Dermatology",
                            year: 2016),
            ]
        ),
        LearnModule(
            id: "wh_vit_d",
            section: .whatHelps,
            title: "Vitamin D + your hair",
            teaser: "When it matters.",
            readTime: "2 min read",
            body: [
                LearnBodySection(paragraphs: [
                    "Vitamin D receptors live in the hair follicle. Deficiency is linked to several types of hair loss in research, though the data for telogen effluvium specifically is less clean.",
                    "If you haven't had a vitamin D level checked since pregnancy, it's a reasonable thing to ask for at your next visit. Repletion is cheap and easy if needed."
                ]),
            ],
            sources: [
                LearnSource(authors: "Rasheed H et al.",
                            title: "Serum ferritin and vitamin D in female hair loss",
                            publication: "Skin Pharmacology and Physiology",
                            year: 2013),
            ]
        ),
        LearnModule(
            id: "wh_scalp",
            section: .whatHelps,
            title: "Scalp care that actually matters",
            teaser: "What helps, what's noise.",
            readTime: "3 min read",
            body: [
                LearnBodySection(paragraphs: [
                    "Gentle is enough. A mild sulfate-free shampoo every 2–3 days, a conditioner you actually use, and a wide-tooth comb on wet hair will protect what you have without doing anything dramatic.",
                    "Tight ponytails and slick buns concentrate breakage at the same spots. Loose styles, silk pillowcases, and skipping daily heat tools is the boring-but-effective combo."
                ]),
            ],
            sources: [
                LearnSource(authors: "American Academy of Dermatology",
                            title: "Tips for healthier hair",
                            publication: "AAD Patient Guidance",
                            year: 2024,
                            url: URL(string: "https://www.aad.org/public/everyday-care/hair-scalp-care/hair")),
            ]
        ),
    ]

    // MARK: Marketing vs. evidence

    public static let marketingVsEvidence: [LearnModule] = [
        LearnModule(
            id: "me_nutrafol",
            section: .marketingVsEvidence,
            title: "Nutrafol, Vegamour, and you",
            teaser: "What's worth it.",
            readTime: "4 min read",
            body: [
                LearnBodySection(paragraphs: [
                    "Most postpartum hair brands cite their own funded studies. That's not automatically bad — but it's a thinner kind of evidence than an independent trial. For postpartum telogen effluvium specifically, the strongest interventions remain time, iron repletion when indicated, and ferritin optimization.",
                    "If a multivitamin feels supportive and you can afford it, that's fine. Just know you're paying for a marketing experience as much as a clinical one."
                ]),
            ],
            sources: [
                LearnSource(authors: "Ablon G",
                            title: "Six-month, double-blind, placebo-controlled, multi-center study of a nutraceutical for thinning hair",
                            publication: "Journal of Drugs in Dermatology",
                            year: 2018),
            ]
        ),
        LearnModule(
            id: "me_supplements",
            section: .marketingVsEvidence,
            title: "The supplement aisle you can skip",
            teaser: "An honest take.",
            readTime: "3 min read",
            body: [
                LearnBodySection(paragraphs: [
                    "Biotin gummies are the postpartum aisle's most-bought, least-evidenced product. Unless you have a true biotin deficiency (rare), more biotin won't speed up regrowth — but it can interfere with thyroid blood tests if you're taking high doses.",
                    "Save the money. Spend it on a ferritin check, a good conditioner, or an extra hour of childcare so you can nap."
                ]),
            ],
            sources: [
                LearnSource(authors: "Patel DP, Swink SM, Castelo-Soccio L",
                            title: "A Review of the Use of Biotin for Hair Loss",
                            publication: "Skin Appendage Disorders",
                            year: 2017),
            ]
        ),
    ]

    // MARK: When to see a dermatologist

    public static let whenToSeeADerm: [LearnModule] = [
        LearnModule(
            id: "dr_red_flags",
            section: .whenToSeeADerm,
            title: "Red flags worth a 15-minute visit",
            teaser: "Not alarmist — practical.",
            readTime: "3 min read",
            body: [
                LearnBodySection(paragraphs: [
                    "Most postpartum shedding resolves on its own. The handful of patterns that are worth a derm visit: shed that's still heavy past 12 months, patches of bare scalp, a visibly widening center part, scalp itching or burning, or new asymmetry.",
                    "Bringing photos helps. The dermatologist can scope your scalp, check ferritin and thyroid, and rule out the small-but-not-zero chance it's something other than postpartum telogen effluvium."
                ]),
            ],
            sources: [
                LearnSource(authors: "American Academy of Dermatology",
                            title: "When to see a dermatologist about hair loss",
                            publication: "AAD Patient Guidance",
                            year: 2024,
                            url: URL(string: "https://www.aad.org/public/diseases/hair-loss")),
            ]
        ),
        LearnModule(
            id: "dr_what_to_say",
            section: .whenToSeeADerm,
            title: "What to say when you go",
            teaser: "Three questions to bring up.",
            readTime: "2 min read",
            body: [
                LearnBodySection(paragraphs: [
                    "Three sentences that get a postpartum-savvy derm to the point fast:",
                    "1) \"I'm <X> months postpartum and I've been shedding heavily since month <Y>.\" 2) \"Can we check my ferritin, full iron panel, TSH, and vitamin D?\" 3) \"Can you scope my scalp to confirm this looks like telogen effluvium and not something else?\""
                ]),
            ],
            sources: [
                LearnSource(authors: "Mirmirani P, Hessol NA, Maurer TA",
                            title: "Hair Disorders in Women",
                            publication: "Dermatologic Clinics",
                            year: 2010),
            ]
        ),
    ]
}
