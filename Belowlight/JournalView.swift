import SwiftUI

struct JournalView: View {
    @EnvironmentObject var store: BelowStore
    @State private var selected: Creature? = nil

    @Environment(\.horizontalSizeClass) private var hSize
    private var cols: [GridItem] {
        Adaptive.grid(Adaptive.columns(2, 4, isRegular: hSize == .regular))
    }

    var body: some View {
        ZStack {
            OceanBackdrop(colors: [Sea.deep, Sea.abyss, Sea.trench])
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    BannerHeader(image: "banner_journal",
                                 title: "Field Journal",
                                 caption: "Every creature you have found")
                    RankHeroCard()
                    overviewCard

                    ForEach(Ocean.zones) { zone in
                        zoneSection(zone)
                    }
                    Color.clear.frame(height: 90)
                }
                .adaptiveColumn()
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
        }
        .navigationBarHidden(true)
        .sheet(item: $selected) { c in
            CreatureDetailView(creature: c).environmentObject(store)
        }
    }

    /// The history array is trimmed to the most recent 60 entries, so once it is
    /// full the true lifetime count may be higher — say "at least" only then;
    /// otherwise the count is exact.
    private var expeditionSummary: String {
        let count = store.expeditionHistory.count
        let noun = count == 1 ? "expedition" : "expeditions"
        let prefix = count >= 60 ? "At least " : ""
        return "\(prefix)\(count) \(noun) completed"
    }

    private var overviewCard: some View {
        GlassCard {
            HStack(spacing: 16) {
                ProgressRing(progress: store.overallProgress, size: 68, lineWidth: 7)
                VStack(alignment: .leading, spacing: 5) {
                    Text("\(store.discoveredCount) of \(Ocean.total) discovered")
                        .font(.belowBody(16, .bold)).foregroundColor(Sea.ink)
                    Text("\(store.bioDiscoveredCount) that glow · \(store.unlockedAwardsCount)/\(Ocean.awards.count) awards")
                        .font(.belowBody(12)).foregroundColor(Sea.inkSoft)
                    Text("Deepest dive: \(store.deepestReached.formattedDepth) m")
                        .font(.belowBody(12, .semibold)).foregroundColor(Sea.aqua)
                    Text(expeditionSummary)
                        .font(.belowBody(12, .semibold)).foregroundColor(Sea.gold)
                }
                Spacer()
            }
        }
    }

    private func zoneSection(_ zone: DepthZone) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Rectangle().fill(zone.accent).frame(width: 4, height: 30).clipShape(Capsule())
                VStack(alignment: .leading, spacing: 1) {
                    Text(zone.name).font(.belowTitle(18)).foregroundColor(Sea.ink)
                    Text(zone.depthLabel).font(.belowBody(11, .semibold)).foregroundColor(zone.accent)
                }
                Spacer()
                Text("\(store.discoveredIn(zone.id))/\(store.totalIn(zone.id))")
                    .font(.belowMono(14, .bold)).foregroundColor(Sea.inkSoft)
            }
            LazyVGrid(columns: cols, spacing: 12) {
                ForEach(Ocean.creatures(inZone: zone.id)) { c in
                    JournalCell(creature: c, discovered: store.isDiscovered(c.id), accent: zone.accent) {
                        if store.isDiscovered(c.id) {
                            Haptics.light()
                            selected = c
                        }
                    }
                }
            }
        }
    }
}

private struct JournalCell: View {
    let creature: Creature
    let discovered: Bool
    let accent: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(discovered ? accent.opacity(0.14) : Sea.panel.opacity(0.5))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(discovered ? accent.opacity(0.4) : Sea.stroke.opacity(0.3), lineWidth: 1))
                    if discovered {
                        CreatureImage(slug: creature.id)
                            .frame(height: 84).padding(6)
                    } else {
                        ZStack {
                            CreatureImage(slug: creature.id)
                                .frame(height: 84).padding(6)
                                .colorMultiply(Color(red: 0.06, green: 0.11, blue: 0.18))
                                .opacity(0.85)
                            Text("?").font(.belowTitle(30)).foregroundColor(Sea.inkFaint)
                        }
                    }
                }
                .frame(height: 100)

                Text(discovered ? creature.name : "Undiscovered")
                    .font(.belowBody(12.5, discovered ? .bold : .medium))
                    .foregroundColor(discovered ? Sea.ink : Sea.inkFaint)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
        }
        .buttonStyle(PressStyle())
    }
}
