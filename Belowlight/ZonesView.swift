import SwiftUI

struct ZonesView: View {
    @EnvironmentObject var store: BelowStore

    var body: some View {
        ZStack {
            OceanBackdrop(colors: [Sea.shallow, Sea.deep, Sea.trench])
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    BannerHeader(image: "banner_zones",
                                 title: "Ocean Zones",
                                 caption: "Five layers from surface to trench")

                    columnDiagram

                    VStack(spacing: 12) {
                        ForEach(Ocean.zones) { zone in
                            NavigationLink(destination: ZoneDetailView(zone: zone).environmentObject(store)) {
                                ZoneCard(zone: zone,
                                         found: store.discoveredIn(zone.id),
                                         total: store.totalIn(zone.id))
                            }
                            .buttonStyle(PressStyle())
                        }
                    }

                    NavigationLink(destination: LandmarksView()) {
                        linkRow(title: "Marks Along the Dive",
                                subtitle: "13 depths that reveal the scale",
                                accent: Sea.gold)
                    }.buttonStyle(PressStyle())

                    NavigationLink(destination: BiomesView()) {
                        linkRow(title: "Places in the Deep",
                                subtitle: "\(Ocean.biomes.count) worlds within the ocean",
                                accent: Sea.coral)
                    }.buttonStyle(PressStyle())

                    NavigationLink(destination: GlossaryView()) {
                        linkRow(title: "Ocean Glossary",
                                subtitle: "\(Ocean.glossary.count) terms of the deep",
                                accent: Sea.teal)
                    }.buttonStyle(PressStyle())

                    Color.clear.frame(height: 90)
                }
                .adaptiveColumn()
                .padding(.horizontal, 16).padding(.top, 8)
            }
        }
        .navigationBarHidden(true)
    }

    private var columnDiagram: some View {
        GlassCard {
            VStack(spacing: 0) {
                ForEach(Ocean.zones) { zone in
                    HStack(spacing: 12) {
                        Text(zone.depthLabel)
                            .font(.belowMono(10, .semibold)).foregroundColor(Sea.inkSoft)
                            .frame(width: 96, alignment: .leading)
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(LinearGradient(colors: zone.colors, startPoint: .top, endPoint: .bottom))
                            .frame(height: 42)
                            .overlay(alignment: .leading) {
                                Text(zone.name).font(.belowBody(13, .bold))
                                    .foregroundColor(.white).shadow(color: .black.opacity(0.5), radius: 2)
                                    .padding(.leading, 10)
                            }
                            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(zone.accent.opacity(0.5), lineWidth: 1))
                    }
                    .padding(.vertical, 3)
                }
            }
        }
    }

    private func linkRow(title: String, subtitle: String, accent: Color) -> some View {
        GlassCard(tint: Sea.panel) {
            HStack(spacing: 12) {
                Circle().fill(accent.opacity(0.2))
                    .frame(width: 40, height: 40)
                    .overlay(Circle().stroke(accent.opacity(0.5), lineWidth: 1))
                    .overlay(WaveShape(amplitude: 0.5, cycles: 1.2).stroke(accent, lineWidth: 2).frame(width: 20, height: 10))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.belowBody(15, .bold)).foregroundColor(Sea.ink)
                    Text(subtitle).font(.belowBody(12)).foregroundColor(Sea.inkSoft)
                }
                Spacer()
                ChevronGlyph(pointing: .trailing, size: 16, color: Sea.inkFaint)
            }
        }
    }
}

// MARK: - Zone card

private struct ZoneCard: View {
    let zone: DepthZone
    let found: Int
    let total: Int
    var body: some View {
        GlassCard(tint: Sea.card) {
            HStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(LinearGradient(colors: zone.colors, startPoint: .top, endPoint: .bottom))
                    .frame(width: 52, height: 62)
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(zone.accent.opacity(0.5), lineWidth: 1))
                VStack(alignment: .leading, spacing: 3) {
                    Text(zone.name).font(.belowTitle(18)).foregroundColor(Sea.ink)
                    Text(zone.tagline).font(.belowBody(12)).foregroundColor(Sea.inkSoft)
                    HStack(spacing: 8) {
                        Pill(text: zone.depthLabel, color: zone.accent)
                        Text("\(found)/\(total)").font(.belowMono(12, .bold)).foregroundColor(Sea.inkSoft)
                    }
                    .padding(.top, 2)
                }
                Spacer()
                ChevronGlyph(pointing: .trailing, size: 16, color: Sea.inkFaint)
            }
        }
    }
}

// MARK: - Zone detail

struct ZoneDetailView: View {
    @EnvironmentObject var store: BelowStore
    let zone: DepthZone
    @State private var selected: Creature? = nil

    var body: some View {
        ZStack {
            LinearGradient(colors: zone.colors + [Sea.trench],
                           startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            BubblesLayer(count: 14, tint: zone.accent, enabled: store.bubblesOn).ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(zone.name).font(.belowTitle(30)).foregroundColor(Sea.ink)
                        Text("\(zone.sci) · \(zone.depthLabel)")
                            .font(.belowBody(14, .semibold)).foregroundColor(zone.accent)
                    }
                    .padding(.top, 4)

                    Text(zone.blurb).font(.belowBody(15)).foregroundColor(Sea.inkSoft)
                        .fixedSize(horizontal: false, vertical: true).lineSpacing(3)

                    HStack(spacing: 10) {
                        StatChip(label: "Light", value: zone.light, accent: Sea.gold)
                        StatChip(label: "Temp", value: zone.temp, accent: Sea.coral)
                        StatChip(label: "Pressure", value: zone.pressureText, accent: Sea.teal)
                    }

                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("About this layer").font(.belowBody(15, .bold)).foregroundColor(Sea.ink)
                            ForEach(Array(zone.facts.enumerated()), id: \.offset) { _, f in
                                HStack(alignment: .top, spacing: 10) {
                                    Circle().fill(zone.accent).frame(width: 7, height: 7).padding(.top, 6)
                                    Text(f).font(.belowBody(14)).foregroundColor(Sea.inkSoft)
                                        .fixedSize(horizontal: false, vertical: true).lineSpacing(2)
                                }
                            }
                        }
                    }

                    Text("Creatures of this zone")
                        .font(.belowBody(16, .bold)).foregroundColor(Sea.ink)
                        .padding(.top, 4)

                    ForEach(Ocean.creatures(inZone: zone.id)) { c in
                        Button {
                            if store.isDiscovered(c.id) { Haptics.light(); selected = c }
                        } label: {
                            ZoneCreatureRow(creature: c, discovered: store.isDiscovered(c.id), accent: zone.accent)
                        }
                        .buttonStyle(PressStyle())
                    }

                    Color.clear.frame(height: 90)
                }
                .padding(.horizontal, 16)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selected) { c in
            CreatureDetailView(creature: c).environmentObject(store)
        }
    }
}

private struct ZoneCreatureRow: View {
    let creature: Creature
    let discovered: Bool
    let accent: Color
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(discovered ? accent.opacity(0.14) : Sea.panel.opacity(0.5))
                CreatureImage(slug: creature.id).frame(height: 52).padding(5)
                    .modifier(DimIf(active: !discovered))
                if !discovered {
                    Text("?").font(.belowTitle(20)).foregroundColor(Sea.inkFaint)
                }
            }
            .frame(width: 68, height: 64)
            VStack(alignment: .leading, spacing: 2) {
                Text(discovered ? creature.name : "Undiscovered")
                    .font(.belowBody(15, .bold)).foregroundColor(discovered ? Sea.ink : Sea.inkFaint)
                Text(discovered ? creature.rangeLabel : "Find it during a dive")
                    .font(.belowBody(12)).foregroundColor(Sea.inkSoft)
            }
            Spacer()
            if discovered { ChevronGlyph(pointing: .trailing, size: 15, color: Sea.inkFaint) }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
            .fill(Sea.card.opacity(0.7))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Sea.stroke.opacity(0.3), lineWidth: 1)))
    }
}

private struct DimIf: ViewModifier {
    let active: Bool
    func body(content: Content) -> some View {
        if active { content.colorMultiply(Color(red: 0.06, green: 0.11, blue: 0.18)).opacity(0.85) }
        else { content }
    }
}

// MARK: - Landmarks screen

struct LandmarksView: View {
    var body: some View {
        ZStack {
            OceanBackdrop(colors: [Sea.deep, Sea.abyss, Sea.trench])
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    Text("Every landmark sits at its true depth — a ladder into the deep.")
                        .font(.belowBody(13)).foregroundColor(Sea.inkSoft)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20).padding(.top, 8)
                    ForEach(Ocean.landmarks) { m in
                        HStack(spacing: 14) {
                            VStack(spacing: 0) {
                                Text(m.depth.formattedDepth).font(.belowMono(16, .bold)).foregroundColor(Sea.gold)
                                Text("metres").font(.belowBody(9, .semibold)).foregroundColor(Sea.gold.opacity(0.7))
                            }
                            .frame(width: 74)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(m.title).font(.belowBody(15, .bold)).foregroundColor(Sea.ink)
                                Text(m.note).font(.belowBody(12)).foregroundColor(Sea.inkSoft)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer()
                        }
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Sea.card.opacity(0.7))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Sea.gold.opacity(0.2), lineWidth: 1)))
                    }
                    Color.clear.frame(height: 90)
                }
                .padding(.horizontal, 16)
            }
        }
        .navigationTitle("Marks Along the Dive")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Glossary screen

struct GlossaryView: View {
    @EnvironmentObject var store: BelowStore
    var body: some View {
        ZStack {
            OceanBackdrop(colors: [Sea.deep, Sea.abyss, Sea.trench])
            ScrollView(showsIndicators: false) {
                // LazyVStack so `.onAppear` below fires only for rows actually
                // scrolled into view — a plain VStack renders all 52 rows up front,
                // firing every `.onAppear` in the same frame and marking every
                // term "opened" (and unlocking the glossary award) just by
                // entering the screen.
                LazyVStack(spacing: 12) {
                    ForEach(Array(Ocean.glossary.enumerated()), id: \.offset) { _, item in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.0).font(.belowBody(15, .bold)).foregroundColor(Sea.aqua)
                            Text(item.1).font(.belowBody(13)).foregroundColor(Sea.inkSoft)
                                .fixedSize(horizontal: false, vertical: true).lineSpacing(2)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Sea.card.opacity(0.7))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Sea.stroke.opacity(0.3), lineWidth: 1)))
                        .onAppear { store.markTermOpened(item.0) }
                    }
                    Color.clear.frame(height: 90)
                }
                .padding(.horizontal, 16).padding(.top, 8)
            }
        }
        .navigationTitle("Ocean Glossary")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Biomes screen

struct BiomesView: View {
    var body: some View {
        ZStack {
            OceanBackdrop(colors: [Sea.deep, Sea.abyss, Sea.trench])
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    Text("The ocean is not one place. These are worlds inside it.")
                        .font(.belowBody(13)).foregroundColor(Sea.inkSoft)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20).padding(.top, 8)

                    ForEach(Ocean.biomes) { b in
                        VStack(alignment: .leading, spacing: 0) {
                            ZStack(alignment: .bottomLeading) {
                                ArtImage(name: b.art, contentMode: .fill, fallback: Sea.panel)
                                    .frame(height: 170)
                                    .frame(maxWidth: .infinity)
                                    .clipped()
                                LinearGradient(colors: [.clear, Sea.trench.opacity(0.85)],
                                               startPoint: .center, endPoint: .bottom)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(b.name).font(.belowTitle(20)).foregroundColor(.white)
                                    Pill(text: "≈ \(b.depth.formattedDepth) m", color: b.accent)
                                }
                                .padding(14)
                            }
                            .frame(height: 170)

                            Text(b.blurb)
                                .font(.belowBody(13)).foregroundColor(Sea.inkSoft)
                                .fixedSize(horizontal: false, vertical: true)
                                .lineSpacing(2)
                                .padding(14)
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 20, style: .continuous)
                                .fill(Sea.card.opacity(0.7))
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .stroke(Sea.stroke.opacity(0.3), lineWidth: 1))
                    }
                    Color.clear.frame(height: 90)
                }
                .adaptiveColumn()
                .padding(.horizontal, 16)
            }
        }
        .navigationTitle("Places in the Deep")
        .navigationBarTitleDisplayMode(.inline)
    }
}
