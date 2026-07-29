import SwiftUI

// A ping that briefly shows where undiscovered creatures are hiding.
// It is a comfort feature, not a resource — no cooldown, no penalty.

struct SonarRings: View {
    @Binding var active: Bool
    var color: Color = Sea.aqua
    // Starts at 1 so resting opacity (1 - wave) is 0 — nothing renders until a
    // ping resets it to 0 and animates it back up. Otherwise this view draws a
    // stray ring dead-centre on screen at rest.
    @State private var wave: CGFloat = 1

    var body: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { i in
                Circle()
                    .stroke(color.opacity(0.5 - Double(i) * 0.13), lineWidth: 2)
                    .scaleEffect(0.15 + wave * (1.1 + CGFloat(i) * 0.5))
                    .opacity(Double(1 - wave))
            }
        }
        .allowsHitTesting(false)
        .onChange(of: active) { on in
            guard on else { return }
            wave = 0
            withAnimation(.easeOut(duration: 1.5)) { wave = 1 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { active = false }
        }
    }
}

struct SonarPingButton: View {
    @Binding var active: Bool
    var action: () -> Void

    var body: some View {
        Button {
            Haptics.soft()
            active = true
            action()
        } label: {
            ZStack {
                Circle().fill(Sea.trench.opacity(0.55))
                    .overlay(Circle().stroke(Sea.aqua.opacity(0.5), lineWidth: 1))
                Canvas { ctx, size in
                    let c = CGPoint(x: size.width / 2, y: size.height / 2)
                    for i in 0..<3 {
                        let r = size.width * (0.12 + Double(i) * 0.13)
                        var p = Path()
                        p.addArc(center: c, radius: r, startAngle: .degrees(-50),
                                 endAngle: .degrees(50), clockwise: false)
                        ctx.stroke(p, with: .color(Sea.aqua.opacity(1 - Double(i) * 0.25)),
                                   style: .init(lineWidth: 2, lineCap: .round))
                    }
                    ctx.fill(Path(ellipseIn: CGRect(x: c.x - 3, y: c.y - 3, width: 6, height: 6)),
                             with: .color(Sea.aqua))
                }
                .frame(width: 30, height: 30)
            }
            .frame(width: 46, height: 46)
        }
        .buttonStyle(PressStyle())
    }
}

/// The pulsing ring drawn around an undiscovered creature after a ping.
struct SonarHighlight: View {
    var color: Color = Sea.aqua
    @State private var pulse = false

    var body: some View {
        Circle()
            .stroke(color.opacity(0.8), lineWidth: 2)
            .frame(width: 96, height: 96)
            .scaleEffect(pulse ? 1.12 : 0.88)
            .opacity(pulse ? 0.25 : 0.85)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    pulse = true
                }
            }
            .allowsHitTesting(false)
    }
}

// MARK: - Daily expedition card

struct ExpeditionCard: View {
    @EnvironmentObject var store: BelowStore

    var body: some View {
        let exp = store.todayExpedition
        let done = store.expeditionComplete
        return GlassCard(tint: done ? Sea.panel : Sea.card) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Text("EXPEDITION OF THE DAY")
                        .font(.belowBody(10, .bold)).foregroundColor(Sea.gold).tracking(1.5)
                    Spacer()
                    if done { CheckGlyph(size: 17, color: Sea.gold) }
                    else { Text("+\(XPAward.expedition) XP")
                        .font(.belowBody(11, .bold)).foregroundColor(Sea.inkFaint) }
                }
                Text(exp.title).font(.belowTitle(19)).foregroundColor(Sea.ink)
                Text(done ? "Completed — a new objective arrives tomorrow." : exp.detail)
                    .font(.belowBody(13)).foregroundColor(Sea.inkSoft)
                    .fixedSize(horizontal: false, vertical: true)
                if !done {
                    GeometryReader { g in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Sea.stroke.opacity(0.3)).frame(height: 6)
                            Capsule().fill(Sea.gold)
                                .frame(width: g.size.width * CGFloat(store.expeditionFraction), height: 6)
                        }
                    }
                    .frame(height: 6)
                }
            }
        }
    }
}
