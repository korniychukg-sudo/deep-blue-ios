import SwiftUI

struct GuideDetailView: View {
    @EnvironmentObject var store: BelowStore
    let guide: Guide
    @State private var selected: Creature? = nil
    @State private var stillHere = false

    private var relatedCreatures: [Creature] {
        guide.creatures.compactMap { Ocean.creature($0) }
    }

    private var relatedTerms: [(String, String)] {
        Ocean.glossary.filter { guide.terms.contains($0.0) }
    }

    var body: some View {
        ZStack {
            OceanBackdrop(colors: [Sea.deep, Sea.abyss, Sea.trench])
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    GeometryReader { geo in
                        ZStack(alignment: .bottomLeading) {
                            ArtImage(name: guide.art, contentMode: .fill, fallback: Sea.panel)
                                .frame(width: geo.size.width, height: 200)
                                .clipped()
                            LinearGradient(colors: [.clear, Sea.trench.opacity(0.88)],
                                           startPoint: .center, endPoint: .bottom)
                            VStack(alignment: .leading, spacing: 4) {
                                Pill(text: guide.category.title, color: guide.category.accent)
                                Text(guide.title).font(.belowTitle(24)).foregroundColor(.white)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(14)
                        }
                        .frame(width: geo.size.width, height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(Sea.stroke.opacity(0.4), lineWidth: 1))
                    }
                    .frame(height: 200)

                    ForEach(Array(guide.body.enumerated()), id: \.offset) { _, para in
                        Text(para)
                            .font(.belowBody(15)).foregroundColor(Sea.inkSoft)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    if !relatedCreatures.isEmpty {
                        Text("Meet them").font(.belowBody(16, .bold)).foregroundColor(Sea.ink)
                            .padding(.top, 4)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(relatedCreatures) { c in
                                    Button { Haptics.light(); selected = c } label: {
                                        VStack(spacing: 6) {
                                            CreatureImage(slug: c.id)
                                                .frame(width: 96, height: 64)
                                            Text(c.name)
                                                .font(.belowBody(11, .semibold)).foregroundColor(Sea.ink)
                                                .lineLimit(1).minimumScaleFactor(0.7)
                                                .frame(width: 104)
                                        }
                                        .padding(8)
                                        .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .fill(Sea.card.opacity(0.7)))
                                    }
                                    .buttonStyle(PressStyle())
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    }

                    if !relatedTerms.isEmpty {
                        Text("Words used here").font(.belowBody(16, .bold)).foregroundColor(Sea.ink)
                            .padding(.top, 4)
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(Array(relatedTerms.enumerated()), id: \.offset) { _, t in
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(t.0).font(.belowBody(14, .bold)).foregroundColor(Sea.aqua)
                                    Text(t.1).font(.belowBody(12.5)).foregroundColor(Sea.inkSoft)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)
                                .background(RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Sea.panel.opacity(0.6)))
                            }
                        }
                    }

                    Color.clear.frame(height: 90)
                }
                .adaptiveColumn()
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Require a few seconds of dwell time before crediting the guide as
            // read, rather than awarding XP the instant the screen appears —
            // long enough to have actually looked at the header, short enough
            // not to feel withheld from someone genuinely reading.
            stillHere = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                if stillHere { store.markGuideRead(guide.id) }
            }
        }
        .onDisappear { stillHere = false }
        .sheet(item: $selected) { c in
            CreatureDetailView(creature: c).environmentObject(store)
        }
    }
}
