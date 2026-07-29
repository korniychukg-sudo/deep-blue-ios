import SwiftUI

struct RootView: View {
    @EnvironmentObject var store: BelowStore
    @State private var tab = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch tab {
                case 0: DiveView()
                case 1: NavigationView { JournalView() }.navigationViewStyle(StackNavigationViewStyle())
                case 2: NavigationView { ZonesView() }.navigationViewStyle(StackNavigationViewStyle())
                case 3: NavigationView { LearnView() }.navigationViewStyle(StackNavigationViewStyle())
                default: NavigationView { MoreView() }.navigationViewStyle(StackNavigationViewStyle())
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            tabBar
        }
        .ignoresSafeArea(.keyboard)
    }

    private var tabBar: some View {
        HStack(spacing: 0) {
            tabButton(0, "Dive",    AnyView(DiveGlyph(size: 23, color: color(0))))
            tabButton(1, "Journal", AnyView(JournalGlyph(size: 23, color: color(1))))
            tabButton(2, "Zones",   AnyView(ZonesGlyph(size: 23, color: color(2))))
            tabButton(3, "Learn",   AnyView(LearnGlyph(size: 23, color: color(3))))
            tabButton(4, "More",    AnyView(MoreGlyph(size: 23, color: color(4))))
        }
        .padding(.top, 9)
        .padding(.bottom, 3)
        .background(
            Sea.panel
                .overlay(Rectangle().fill(Sea.stroke.opacity(0.35)).frame(height: 0.6), alignment: .top)
                .edgesIgnoringSafeArea(.bottom)
        )
    }

    private func color(_ i: Int) -> Color {
        tab == i ? Sea.aqua : Sea.inkFaint
    }

    private func tabButton(_ index: Int, _ label: String, _ icon: AnyView) -> some View {
        Button {
            if tab != index { Haptics.soft() }
            tab = index
        } label: {
            VStack(spacing: 5) {
                icon.frame(height: 26)
                Text(label)
                    .font(.belowBody(10.5, .semibold))
                    .foregroundColor(color(index))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 2)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
    }
}
