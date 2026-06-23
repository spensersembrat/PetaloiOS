//
//  TabRoot.swift
//  Petalo — App
//
//  Source of truth: docs/FLOWS_AND_SCREENS.md §1.1.
//
//  Three tabs, never four. Settings lives in Today's header (gear icon).
//
//  Visual chrome: warm cream tab bar that sits flush with the Today
//  background — no hard separator. Selected tab uses the rose-deep accent
//  with a hierarchical SF Symbol fill; unselected uses inkSoft. This is the
//  in-app "premium not stock" feel without going midnight (Brand §4.3 +
//  user-confirmed "warm premium" direction).
//

import SwiftUI

struct TabRoot: View {

    /// Single source of truth for tab selection. Bound to the TabView
    /// below AND injected into the environment so every tab (and any
    /// deep-link handler) can switch tabs without owning a binding.
    /// See TabNavigator.swift for the rationale.
    @State private var navigator: TabNavigator

    enum Tab: Hashable, RawRepresentable {
        case today, timeline, learn

        var rawValue: String {
            switch self {
            case .today: return "today"
            case .timeline: return "timeline"
            case .learn: return "learn"
            }
        }

        init?(rawValue: String) {
            switch rawValue.lowercased() {
            case "today":    self = .today
            case "timeline": self = .timeline
            case "learn":    self = .learn
            default: return nil
            }
        }
    }

    init() {
        Self.configureTabBarAppearance()
        self._navigator = State(initialValue: TabNavigator(initial: Self.initialTab()))
    }

    /// DEBUG-only convenience — drop in with `-PetaloStartingTab timeline` (or
    /// `learn`/`today`) to land directly on a given tab. Skips silently in
    /// RELEASE. Useful while screenshotting / testing flows.
    private static func initialTab() -> Tab {
        #if DEBUG
        let args = CommandLine.arguments
        if let idx = args.firstIndex(of: "-PetaloStartingTab"),
           idx + 1 < args.count,
           let tab = Tab(rawValue: args[idx + 1]) {
            return tab
        }
        if let env = ProcessInfo.processInfo.environment["PETALO_STARTING_TAB"],
           let tab = Tab(rawValue: env) {
            return tab
        }
        #endif
        return .today
    }

    var body: some View {
        // `@Bindable` projects the @Observable's properties so the
        // TabView's selection writes back through the navigator and
        // any environment consumer sees the change in lockstep.
        @Bindable var nav = navigator
        TabView(selection: $nav.selectedTab) {
            NavigationStack { TodayView() }
                .tabItem {
                    Label("Today", systemImage: "sun.max.fill")
                }
                .tag(Tab.today)

            NavigationStack { TimelineView() }
                .tabItem {
                    Label("Timeline", systemImage: "photo.on.rectangle.angled")
                }
                .tag(Tab.timeline)

            NavigationStack { LearnLibraryView() }
                .tabItem {
                    Label("Learn", systemImage: "book.fill")
                }
                .tag(Tab.learn)
        }
        .tint(PetaloColors.Quiet.accent)
        // Soft tactile confirmation on every tab switch. `petalTapSecondary`
        // is the lightest brand tap so repeated tab hopping never fatigues.
        .onChange(of: nav.selectedTab) { _, _ in
            HapticEngine.shared.fire(.petalTapSecondary)
        }
        // Make the navigator available to every tab + every nested
        // view. Children read it via `@Environment(TabNavigator.self)`.
        .environment(navigator)
    }

    /// Warm in-app tab bar appearance. Done once at init — `UITabBarAppearance`
    /// is global state and won't pollute other windows because we only ever
    /// have one app-mode window above the paywall gate.
    private static func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.backgroundColor = UIColor(PetaloColors.Quiet.background)
            .withAlphaComponent(0.92)
        // Soft cream separator instead of the system 1px hairline — keeps the
        // page-to-bar transition continuous.
        appearance.shadowColor = UIColor(PetaloColors.Bloom.peach).withAlphaComponent(0.28)

        let normal: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(PetaloColors.Bloom.inkSoft),
            .font: UIFont.systemFont(ofSize: 11, weight: .medium),
        ]
        let selected: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor(PetaloColors.Quiet.accent),
            .font: UIFont.systemFont(ofSize: 11, weight: .semibold),
        ]

        for state in [appearance.stackedLayoutAppearance,
                      appearance.inlineLayoutAppearance,
                      appearance.compactInlineLayoutAppearance] {
            state.normal.iconColor = UIColor(PetaloColors.Bloom.inkSoft)
            state.normal.titleTextAttributes = normal
            state.selected.iconColor = UIColor(PetaloColors.Quiet.accent)
            state.selected.titleTextAttributes = selected
        }

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

#Preview {
    TabRoot()
        .modelContainer(PersistenceController.makeInMemoryContainer())
}
