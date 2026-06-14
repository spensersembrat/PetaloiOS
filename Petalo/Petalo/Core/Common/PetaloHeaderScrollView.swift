//
//  PetaloHeaderScrollView.swift
//  Petalo — Core / Common
//
//  A scroll container that mimics the native iOS large-title behavior, but
//  with our own chrome:
//
//   • At rest, a large Fraunces (Bloom) page title sits at the top of the
//     scrolling content, with an optional trailing control (the Settings
//     gear on Today) *inline* with the title.
//   • As the user scrolls, the large title moves up and out of view and a
//     compact, centered title bar (blurred material, like the system inline
//     navigation bar) fades in and pins to the top — carrying the same title
//     and trailing control.
//
//  This gives the "fade into the native iOS header on scroll" feel while
//  keeping the gear inline with the title and avoiding the tall empty band
//  the stock large-title bar reserves.
//

import SwiftUI

private struct HeaderCollapseKey: PreferenceKey {
    static let defaultValue: CGFloat = .greatestFiniteMagnitude
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = min(value, nextValue())
    }
}

struct PetaloHeaderScrollView<Trailing: View, Content: View>: View {

    let title: String
    @ViewBuilder var trailing: () -> Trailing
    @ViewBuilder var content: () -> Content

    init(_ title: String,
         @ViewBuilder trailing: @escaping () -> Trailing,
         @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.trailing = trailing
        self.content = content
    }

    @State private var collapsed = false

    private let coordinateSpaceName = "petaloHeaderScroll"

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                PetaloPageHeader(title) { trailing() }
                    .background(
                        GeometryReader { geo in
                            Color.clear.preference(
                                key: HeaderCollapseKey.self,
                                value: geo.frame(in: .named(coordinateSpaceName)).maxY
                            )
                        }
                    )
                content()
            }
        }
        .coordinateSpace(name: coordinateSpaceName)
        .scrollIndicators(.hidden)
        .onPreferenceChange(HeaderCollapseKey.self) { maxY in
            // `maxY` is the bottom edge of the large header in scroll-space.
            // Once it crosses (just past) the top, swap to the compact bar.
            let shouldCollapse = maxY < 8
            if shouldCollapse != collapsed {
                withAnimation(.easeInOut(duration: 0.2)) { collapsed = shouldCollapse }
            }
        }
        .overlay(alignment: .top) { collapsedBar }
    }

    private var collapsedBar: some View {
        ZStack {
            Text(title)
                .font(.system(size: 17, weight: .semibold, design: .serif))
                .foregroundStyle(PetaloColors.Bloom.ink)
            HStack {
                Spacer()
                trailing()
            }
            .padding(.horizontal, PetaloSpacing.screenHorizontal)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 44)
        .background(.ultraThinMaterial, ignoresSafeAreaEdges: .top)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(PetaloColors.Bloom.inkSoft.opacity(0.12))
                .frame(height: 0.5)
        }
        .opacity(collapsed ? 1 : 0)
        .allowsHitTesting(collapsed)
    }
}

extension PetaloHeaderScrollView where Trailing == EmptyView {
    init(_ title: String, @ViewBuilder content: @escaping () -> Content) {
        self.init(title, trailing: { EmptyView() }, content: content)
    }
}
