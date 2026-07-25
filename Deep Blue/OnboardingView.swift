import SwiftUI

struct OnboardingView: View {
    var onDone: () -> Void
    @State private var page = 0

    private struct Page {
        let title: String
        let body: String
    }
    private let pages: [Page] = [
        Page(title: "Welcome to Deep Blue",
             body: "Scroll down and descend from the sunlit surface all the way to the floor of the deepest ocean trench — over 10 kilometres straight down."),
        Page(title: "Meet the Deep",
             body: "Thirty-six real ocean animals wait at their true depths. Tap one as you pass to discover it and add it to your journal, with facts about how it lives."),
        Page(title: "Zones, Scale & Awards",
             body: "Pass landmarks — from the scuba limit to the Titanic to Challenger Deep — that reveal just how deep the ocean goes. Explore five distinct zones and earn awards as you go."),
    ]

    var body: some View {
        ZStack {
            LinearGradient(colors: [Sea.shallow, Sea.deep, Sea.trench],
                           startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            BubblesLayer(count: 20, tint: Sea.glow).ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer()
                illustration(for: page)
                    .frame(height: 210)
                    .padding(.bottom, 26)

                VStack(spacing: 14) {
                    Text(pages[page].title)
                        .font(.deepTitle(28)).foregroundColor(Sea.ink)
                        .multilineTextAlignment(.center)
                    Text(pages[page].body)
                        .font(.deepBody(16)).foregroundColor(Sea.inkSoft)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                        .padding(.horizontal, 30)
                }
                .id(page)
                .transition(.opacity)

                Spacer()

                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { i in
                        Capsule()
                            .fill(i == page ? Sea.aqua : Sea.stroke.opacity(0.5))
                            .frame(width: i == page ? 22 : 8, height: 8)
                            .animation(.spring(response: 0.3), value: page)
                    }
                }
                .padding(.bottom, 22)

                PrimaryButton(title: page == pages.count-1 ? "Begin the Dive" : "Next") {
                    Haptics.light()
                    if page < pages.count-1 {
                        withAnimation(.easeInOut(duration: 0.3)) { page += 1 }
                    } else {
                        onDone()
                    }
                }
                .padding(.horizontal, 34)

                Button {
                    onDone()
                } label: {
                    Text("Skip")
                        .font(.deepBody(14, .semibold)).foregroundColor(Sea.inkFaint)
                        .padding(.top, 14)
                }
                .opacity(page == pages.count-1 ? 0 : 1)

                Spacer().frame(height: 26)
            }
        }
    }

    @ViewBuilder
    private func illustration(for page: Int) -> some View {
        switch page {
        case 0:
            ZStack {
                RadialGlow(color: Sea.glow, radius: 120, opacity: 0.5)
                DiveGlyph(size: 120, color: Sea.glow)
            }
        case 1:
            ZStack {
                RadialGlow(color: Sea.gold, radius: 130, opacity: 0.35)
                CreatureImage(slug: "anglerfish")
                    .frame(height: 190)
                    .shadow(color: Sea.glow.opacity(0.4), radius: 20)
            }
        default:
            ZStack {
                RadialGlow(color: Sea.teal, radius: 120, opacity: 0.4)
                ZonesGlyph(size: 120, color: Sea.teal)
            }
        }
    }
}
