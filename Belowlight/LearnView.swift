import SwiftUI

struct LearnView: View {
    @EnvironmentObject var store: BelowStore
    @Environment(\.horizontalSizeClass) private var hSize
    @State private var showQuiz = false

    private var cols: [GridItem] {
        Adaptive.grid(Adaptive.columns(1, 2, isRegular: hSize == .regular))
    }

    var body: some View {
        ZStack {
            OceanBackdrop(colors: [Sea.deep, Sea.abyss, Sea.trench])
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    BannerHeader(image: "banner_learn",
                                 title: "Learn",
                                 caption: "How the ocean actually works")
                    progressCard
                    quizCard
                    NavigationLink(destination: GlossaryView().environmentObject(store)) { glossaryRow }
                        .buttonStyle(PressStyle())

                    ForEach(GuideCategory.allCases, id: \.self) { cat in
                        categorySection(cat)
                    }
                    Color.clear.frame(height: 90)
                }
                .adaptiveColumn()
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
        }
        .navigationBarHidden(true)
        .fullScreenCover(isPresented: $showQuiz) {
            QuizView().environmentObject(store)
        }
    }

    private var progressCard: some View {
        GlassCard {
            HStack(spacing: 16) {
                ProgressRing(progress: store.guidesProgress, size: 64, lineWidth: 7)
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(store.guidesReadCount) of \(Guides.count) guides read")
                        .font(.belowBody(16, .bold)).foregroundColor(Sea.ink)
                    Text("Each guide you finish is worth \(XPAward.guide) XP.")
                        .font(.belowBody(12)).foregroundColor(Sea.inkSoft)
                }
                Spacer(minLength: 0)
            }
        }
    }

    private var quizCard: some View {
        Button { Haptics.light(); showQuiz = true } label: {
            GlassCard(tint: Sea.card) {
                HStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Take the Quiz").font(.belowTitle(18)).foregroundColor(Sea.ink)
                        Text("Ten questions, drawn fresh each round.")
                            .font(.belowBody(12)).foregroundColor(Sea.inkSoft)
                        if store.quizRounds > 0 {
                            Pill(text: "Best \(store.quizBest)/10", color: Sea.gold)
                                .padding(.top, 2)
                        }
                    }
                    Spacer(minLength: 0)
                    ChevronGlyph(pointing: .trailing, size: 16, color: Sea.inkFaint)
                }
            }
        }
        .buttonStyle(PressStyle())
    }

    private var glossaryRow: some View {
        GlassCard(tint: Sea.panel) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Ocean Glossary").font(.belowBody(15, .bold)).foregroundColor(Sea.ink)
                    Text("\(Ocean.glossary.count) terms · \(store.termsOpened.count) opened")
                        .font(.belowBody(12)).foregroundColor(Sea.inkSoft)
                }
                Spacer()
                ChevronGlyph(pointing: .trailing, size: 15, color: Sea.inkFaint)
            }
        }
    }

    private func categorySection(_ cat: GuideCategory) -> some View {
        let guides = Guides.inCategory(cat)
        let read = guides.filter { store.isGuideRead($0.id) }.count
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Rectangle().fill(cat.accent).frame(width: 4, height: 30).clipShape(Capsule())
                Text(cat.title).font(.belowTitle(18)).foregroundColor(Sea.ink)
                Spacer()
                Text("\(read)/\(guides.count)")
                    .font(.belowMono(13, .bold)).foregroundColor(Sea.inkSoft)
            }
            LazyVGrid(columns: cols, spacing: 12) {
                ForEach(guides) { g in
                    NavigationLink(destination: GuideDetailView(guide: g).environmentObject(store)) {
                        GuideCard(guide: g, read: store.isGuideRead(g.id))
                    }
                    .buttonStyle(PressStyle())
                }
            }
        }
    }
}

private struct GuideCard: View {
    let guide: Guide
    let read: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                ArtImage(name: guide.art, contentMode: .fill, fallback: Sea.panel)
                    .frame(height: 110)
                    .frame(maxWidth: .infinity)
                    .clipped()
                if read {
                    CheckGlyph(size: 18, color: guide.category.accent)
                        .padding(7)
                        .background(Circle().fill(Sea.trench.opacity(0.7)))
                        .padding(8)
                }
            }
            .frame(height: 110)

            VStack(alignment: .leading, spacing: 3) {
                Text(guide.title)
                    .font(.belowBody(14.5, .bold)).foregroundColor(Sea.ink)
                    .lineLimit(2).fixedSize(horizontal: false, vertical: true)
                Text(guide.teaser)
                    .font(.belowBody(11.5)).foregroundColor(Sea.inkSoft)
                    .lineLimit(2).fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
        }
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Sea.card.opacity(0.75)))
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
            .stroke(read ? guide.category.accent.opacity(0.45) : Sea.stroke.opacity(0.3), lineWidth: 1))
    }
}
