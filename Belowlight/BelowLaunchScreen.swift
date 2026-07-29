import SwiftUI

struct BelowLaunchScreen: View {
    @State private var appear = false
    @State private var sink = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Sea.shallow, Sea.deep, Sea.trench],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            BubblesLayer(count: 26, tint: Sea.glow, speed: 1.0)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                ZStack {
                    RadialGlow(color: Sea.glow, radius: 130, opacity: 0.55)
                    Circle()
                        .stroke(Sea.glow.opacity(0.6), lineWidth: 2)
                        .frame(width: 150, height: 150)
                    Circle()
                        .fill(
                            LinearGradient(colors: [Sea.glow, Sea.aqua, Sea.shallow],
                                           startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 108, height: 108)
                        .overlay(
                            Ellipse().fill(Color.white.opacity(0.5))
                                .frame(width: 40, height: 28)
                                .blur(radius: 8)
                                .offset(x: -22, y: -26)
                        )
                        .shadow(color: Sea.glow.opacity(0.7), radius: 24)
                }
                .scaleEffect(appear ? 1 : 0.7)
                .opacity(appear ? 1 : 0)
                .offset(y: sink ? 8 : -8)

                VStack(spacing: 6) {
                    Text("Belowlight")
                        .font(.belowTitle(34)).foregroundColor(Sea.ink)
                    Text("Dive from the surface to the deep")
                        .font(.belowBody(14)).foregroundColor(Sea.inkSoft)
                }
                .opacity(appear ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.7)) { appear = true }
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) { sink = true }
        }
    }
}
