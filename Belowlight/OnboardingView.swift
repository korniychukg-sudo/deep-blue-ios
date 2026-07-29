import SwiftUI

struct OnboardingView: View {
    var onDone: () -> Void
    @State private var page = 0

    private struct Page {
        let title: String
        let body: String
    }
    private let pages: [Page] = [
        Page(title: "Welcome to Belowlight",
             body: "Descend from the sunlit surface to the floor of the deepest ocean trench — over 10 kilometres straight down, on one continuous scale."),
        Page(title: "Pilot Your Craft",
             body: "Begin a descent and your vessel sinks for you. Below 1,000 m only your lamp is left, and creatures drift into the beam out of the dark."),
        Page(title: "Earn the Depths",
             body: "Identify 50 real animals at their true depths, complete a new expedition each day, and rise through eight diver ranks, unlocking craft that reach further down as you climb."),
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
                        .font(.belowTitle(28)).foregroundColor(Sea.ink)
                        .multilineTextAlignment(.center)
                    Text(pages[page].body)
                        .font(.belowBody(16)).foregroundColor(Sea.inkSoft)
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
                        .font(.belowBody(14, .semibold)).foregroundColor(Sea.inkFaint)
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
