import SwiftUI

// Canvas-drawn rank badges — one silhouette per rank, no PNGs.

struct RankEmblem: View {
    let rank: Int          // 1...8
    var size: CGFloat = 62
    var color: Color = Sea.aqua

    var body: some View {
        ZStack {
            Circle().fill(color.opacity(0.16))
            Circle().stroke(color.opacity(0.75), lineWidth: size * 0.045)
            Canvas { ctx, s in
                let w = s.width, h = s.height
                let c = CGPoint(x: w / 2, y: h / 2)
                let lw = size * 0.05

                // Rings grow with rank.
                let rings = min(3, max(0, (rank - 1) / 3))
                for i in 0..<rings {
                    let r = w * (0.30 + Double(i) * 0.07)
                    ctx.stroke(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2)),
                               with: .color(color.opacity(0.35)), lineWidth: lw * 0.7)
                }

                // Chevrons: one per rank, up to four, stacked.
                let chev = min(4, (rank + 1) / 2)
                for i in 0..<chev {
                    let y = c.y - CGFloat(chev - 1) * h * 0.055 + CGFloat(i) * h * 0.11
                    var p = Path()
                    p.move(to: CGPoint(x: c.x - w * 0.17, y: y - h * 0.035))
                    p.addLine(to: CGPoint(x: c.x, y: y + h * 0.045))
                    p.addLine(to: CGPoint(x: c.x + w * 0.17, y: y - h * 0.035))
                    ctx.stroke(p, with: .color(color),
                               style: .init(lineWidth: lw, lineCap: .round, lineJoin: .round))
                }

                // The top ranks get a crowning dot.
                if rank >= 7 {
                    let r = w * 0.05
                    ctx.fill(Path(ellipseIn: CGRect(x: c.x - r, y: h * 0.16 - r, width: r * 2, height: r * 2)),
                             with: .color(color))
                }
            }
            .frame(width: size, height: size)
        }
        .frame(width: size, height: size)
    }
}

struct RankHeroCard: View {
    @EnvironmentObject var store: BelowStore
    @State private var shownXP: Int = 0

    var body: some View {
        GlassCard(tint: Sea.card) {
            HStack(spacing: 14) {
                RankEmblem(rank: store.rank.number, size: 64, color: Sea.aqua)
                VStack(alignment: .leading, spacing: 4) {
                    Text(store.rank.name).font(.belowTitle(19)).foregroundColor(Sea.ink)
                    Text("\(shownXP) XP").font(.belowMono(13, .bold)).foregroundColor(Sea.aqua)
                    if let next = store.nextRank {
                        GeometryReader { g in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Sea.stroke.opacity(0.3)).frame(height: 5)
                                Capsule().fill(Sea.aqua)
                                    .frame(width: g.size.width * CGFloat(store.rankProgress), height: 5)
                            }
                        }
                        .frame(height: 5)
                        Text("\(next.xp - store.xp) XP to \(next.name)")
                            .font(.belowBody(11)).foregroundColor(Sea.inkFaint)
                    } else {
                        Text("Highest rank reached.")
                            .font(.belowBody(11, .semibold)).foregroundColor(Sea.gold)
                    }
                }
                Spacer(minLength: 0)
            }
        }
        .onAppear {
            shownXP = 0
            withAnimation(.easeOut(duration: 0.9)) { shownXP = store.xp }
        }
    }
}
