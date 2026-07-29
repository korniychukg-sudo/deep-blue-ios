import SwiftUI

struct CreatureDetailView: View {
    @EnvironmentObject var store: BelowStore
    @Environment(\.presentationMode) var presentation
    let creature: Creature

    private var zone: DepthZone { Ocean.zone(creature.zone) }

    var body: some View {
        ZStack {
            LinearGradient(colors: [Sea.deep, Sea.trench],
                           startPoint: .top, endPoint: .bottom).ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 16) {
                    hero
                    tags
                    statRow
                    depthCard
                    factsCard
                    mattersCard
                    zoneCard
                    Color.clear.frame(height: 20)
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
            }
        }
        .overlay(alignment: .topTrailing) { closeButton }
    }

    // MARK: - Hero

    private var hero: some View {
        ZStack(alignment: .bottomLeading) {
            ArtImage(name: "card_\(creature.id)", contentMode: .fill, fallback: Sea.panel)
                .frame(height: 260)
                .frame(maxWidth: .infinity)
                .clipped()
            LinearGradient(colors: [.clear, Sea.trench.opacity(0.85)],
                           startPoint: .center, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 3) {
                Text(creature.name)
                    .font(.belowTitle(26)).foregroundColor(.white)
                    .fixedSize(horizontal: false, vertical: true)
                if store.showLatin {
                    Text(creature.sci)
                        .font(.belowBody(14)).italic().foregroundColor(.white.opacity(0.8))
                }
            }
            .padding(16)
        }
        .frame(height: 260)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 24, style: .continuous)
            .stroke(Sea.stroke.opacity(0.4), lineWidth: 1))
    }

    // Up to three pills (zone, bioluminescent, conservation status). The worst
    // case — e.g. "Twilight Zone" + "Bioluminescent" + "Data Deficient" — runs
    // wider than the screen on a 320pt-wide iPhone SE (1st gen), which still
    // ships on iOS 15.6. A horizontal scroll view lets the row degrade
    // gracefully instead of overlapping the content beside it; the common
    // two-pill case still just sits flush left, unchanged.
    private var tags: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Pill(text: zone.name, color: zone.accent)
                if creature.glows {
                    HStack(spacing: 5) {
                        GlowDot(color: Sea.glow, size: 7, animate: false)
                        Text("Bioluminescent").font(.belowBody(11, .bold)).foregroundColor(Sea.glow)
                    }
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(Capsule().fill(Sea.glow.opacity(0.14)))
                    .overlay(Capsule().stroke(Sea.glow.opacity(0.4), lineWidth: 1))
                }
                Pill(text: creature.conservation.label, color: creature.conservation.color)
            }
            .padding(.trailing, 2)
        }
    }

    private var statRow: some View {
        HStack(spacing: 10) {
            StatChip(label: "Lives at", value: creature.rangeLabel, accent: Sea.aqua)
            StatChip(label: "Size", value: creature.size, accent: Sea.teal)
        }
    }

    // MARK: - Depth card

    private var depthCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    DepthGlyph(size: 18, color: Sea.aqua)
                    Text("Where it lives").font(.belowBody(15, .bold)).foregroundColor(Sea.ink)
                    Spacer()
                }
                DepthScaleBar(rangeTop: creature.rangeTop, rangeBottom: creature.rangeBottom)
                    .frame(height: 30)
                HStack {
                    Text("Surface").font(.belowBody(10, .semibold)).foregroundColor(Sea.inkFaint)
                    Spacer()
                    Text("\(Ocean.maxDepth.formattedDepth) m")
                        .font(.belowBody(10, .semibold)).foregroundColor(Sea.inkFaint)
                }
                Text("Diet: \(creature.diet)")
                    .font(.belowBody(13)).foregroundColor(Sea.inkSoft)
                Divider().background(Sea.stroke.opacity(0.3))
                if store.hasProfile {
                    VStack(alignment: .leading, spacing: 7) {
                        Text(BodyScale.sizePhrase(creature: creature, heightCM: store.profileHeightCM))
                            .font(.belowBody(13, .bold)).foregroundColor(Sea.glow)
                        GeometryReader { g in
                            let ratio = BodyScale.sizeRatio(creature: creature, heightCM: store.profileHeightCM)
                            // Reserve room for the trailing label so the longer bar never
                            // grows to the full track width and pushes its own label off-screen.
                            let avail = max(20, g.size.width - 70)
                            let youW = ratio >= 1 ? avail / CGFloat(max(1, ratio)) : avail
                            let creW = ratio >= 1 ? avail : avail * CGFloat(ratio)
                            VStack(alignment: .leading, spacing: 5) {
                                HStack(spacing: 6) {
                                    Capsule().fill(Sea.inkFaint).frame(width: max(6, youW), height: 8)
                                    Text("you").font(.belowBody(10, .semibold)).foregroundColor(Sea.inkFaint)
                                }
                                HStack(spacing: 6) {
                                    Capsule().fill(creature.accent).frame(width: max(6, creW), height: 8)
                                    Text(creature.name).font(.belowBody(10, .semibold))
                                        .foregroundColor(creature.accent).lineLimit(1)
                                }
                            }
                        }
                        .frame(height: 34)
                    }
                } else {
                    Text("Add your height in More to compare yourself with this animal.")
                        .font(.belowBody(12)).foregroundColor(Sea.inkFaint)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    // MARK: - Facts

    private var factsCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Did you know?").font(.belowBody(15, .bold)).foregroundColor(Sea.ink)
                ForEach(Array(creature.facts.enumerated()), id: \.offset) { _, fact in
                    HStack(alignment: .top, spacing: 10) {
                        Circle().fill(creature.accent).frame(width: 7, height: 7)
                            .padding(.top, 6)
                        Text(fact).font(.belowBody(14)).foregroundColor(Sea.inkSoft)
                            .fixedSize(horizontal: false, vertical: true)
                            .lineSpacing(2)
                    }
                }
            }
        }
    }

    private var mattersCard: some View {
        GlassCard(tint: Sea.panel) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Why it matters").font(.belowBody(15, .bold)).foregroundColor(Sea.ink)
                Text(creature.whyItMatters)
                    .font(.belowBody(14)).foregroundColor(Sea.inkSoft)
                    .fixedSize(horizontal: false, vertical: true).lineSpacing(2)
                HStack(spacing: 8) {
                    Circle().fill(creature.conservation.color).frame(width: 9, height: 9)
                    Text(creature.conservation.note)
                        .font(.belowBody(12)).foregroundColor(Sea.inkFaint)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 2)
            }
        }
    }

    private var zoneCard: some View {
        GlassCard(tint: Sea.panel) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Rectangle().fill(zone.accent).frame(width: 4, height: 30).clipShape(Capsule())
                    VStack(alignment: .leading, spacing: 1) {
                        Text("The \(zone.name)").font(.belowBody(14, .bold)).foregroundColor(Sea.ink)
                        Text("\(zone.sci) · \(zone.depthLabel)")
                            .font(.belowBody(11, .semibold)).foregroundColor(zone.accent)
                    }
                }
                Text(zone.blurb).font(.belowBody(13)).foregroundColor(Sea.inkSoft)
                    .fixedSize(horizontal: false, vertical: true).lineSpacing(2)
            }
        }
    }

    private var closeButton: some View {
        Button { presentation.wrappedValue.dismiss() } label: {
            ZStack {
                Circle().fill(Sea.trench.opacity(0.6))
                    .overlay(Circle().stroke(Sea.stroke.opacity(0.5), lineWidth: 1))
                CloseGlyph(size: 16, color: Sea.ink)
            }
            .frame(width: 34, height: 34)
        }
        .padding(.trailing, 22).padding(.top, 16)
    }
}

// MARK: - Depth scale bar (horizontal ruler with zone bands + range highlight)

struct DepthScaleBar: View {
    let rangeTop: Int
    let rangeBottom: Int

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let startX = xPos(rangeTop, width: w)
            let endX = xPos(rangeBottom, width: w)
            ZStack(alignment: .leading) {
                // zone bands
                HStack(spacing: 0) {
                    ForEach(Ocean.zones) { z in
                        Rectangle()
                            .fill(z.accent.opacity(0.20))
                            .frame(width: bandWidth(z, w: w))
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                .frame(height: 14)

                // range highlight
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(LinearGradient(colors: [Sea.aqua, Sea.glow],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(6, endX - startX), height: 14)
                    .offset(x: startX)
                    .shadow(color: Sea.aqua.opacity(0.5), radius: 4)

                // labels under range
                Text("\(rangeTop.formattedDepth)–\(rangeBottom.formattedDepth) m")
                    .font(.belowMono(10, .bold)).foregroundColor(Sea.ink)
                    .offset(x: min(max(0, startX), w - 110), y: 20)
            }
        }
    }

    private func xPos(_ d: Int, width: CGFloat) -> CGFloat {
        CGFloat(d) / CGFloat(Ocean.maxDepth) * width
    }

    private func bandWidth(_ z: DepthZone, w: CGFloat) -> CGFloat {
        let bottom = min(z.bottom, Ocean.maxDepth)
        return CGFloat(bottom - z.top) / CGFloat(Ocean.maxDepth) * w
    }
}
