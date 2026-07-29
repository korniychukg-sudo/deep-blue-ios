import SwiftUI

struct QuizView: View {
    @EnvironmentObject var store: BelowStore
    @Environment(\.presentationMode) var presentation

    @State private var questions: [QuizQuestion] = []
    @State private var index = 0
    @State private var chosen: Int? = nil
    @State private var score = 0
    @State private var finished = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Sea.deep, Sea.trench], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            if finished {
                resultScreen
            } else if let q = questions.indices.contains(index) ? questions[index] : nil {
                questionScreen(q)
            } else {
                Text("No questions available.")
                    .font(.belowBody(15)).foregroundColor(Sea.inkSoft)
            }
        }
        .overlay(alignment: .topTrailing) { closeButton }
        .onAppear {
            if questions.isEmpty {
                questions = QuizEngine.round(seed: store.quizRounds)
            }
        }
    }

    private func questionScreen(_ q: QuizQuestion) -> some View {
        VStack(spacing: 18) {
            VStack(spacing: 8) {
                Text("QUESTION \(index + 1) OF \(questions.count)")
                    .font(.belowBody(11, .bold)).foregroundColor(Sea.inkFaint).tracking(2)
                GeometryReader { g in
                    ZStack(alignment: .leading) {
                        Capsule().fill(Sea.stroke.opacity(0.3)).frame(height: 5)
                        Capsule().fill(Sea.aqua)
                            .frame(width: g.size.width * CGFloat(index + 1) / CGFloat(max(1, questions.count)),
                                   height: 5)
                    }
                }
                .frame(height: 5)
            }
            .padding(.top, 46)

            Text(q.prompt)
                .font(.belowTitle(21)).foregroundColor(Sea.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 6)

            VStack(spacing: 10) {
                ForEach(Array(q.options.enumerated()), id: \.offset) { i, opt in
                    Button {
                        guard chosen == nil else { return }
                        chosen = i
                        if i == q.answer { score += 1; Haptics.light() } else { Haptics.soft() }
                    } label: {
                        HStack {
                            Text(opt)
                                .font(.belowBody(15, .semibold))
                                .foregroundColor(optionTextColor(i, q))
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 8)
                            if chosen != nil && i == q.answer {
                                CheckGlyph(size: 18, color: Sea.kelp)
                            }
                        }
                        .padding(.horizontal, 15).padding(.vertical, 14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(optionFill(i, q)))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(optionStroke(i, q), lineWidth: 1))
                    }
                    .buttonStyle(PressStyle())
                    .disabled(chosen != nil)
                }
            }

            if chosen != nil {
                Text(q.explanation)
                    .font(.belowBody(13)).foregroundColor(Sea.inkSoft)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 4)
                PrimaryButton(title: index + 1 < questions.count ? "Next" : "See result") {
                    if index + 1 < questions.count {
                        index += 1; chosen = nil
                    } else {
                        store.recordQuiz(score: score)
                        withAnimation { finished = true }
                    }
                }
            }
            Spacer(minLength: 12)
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: Adaptive.contentWidth)
    }

    private func optionFill(_ i: Int, _ q: QuizQuestion) -> Color {
        guard let c = chosen else { return Sea.card.opacity(0.75) }
        if i == q.answer { return Sea.kelp.opacity(0.20) }
        if i == c { return Sea.coral.opacity(0.18) }
        return Sea.card.opacity(0.5)
    }

    private func optionStroke(_ i: Int, _ q: QuizQuestion) -> Color {
        guard let c = chosen else { return Sea.stroke.opacity(0.35) }
        if i == q.answer { return Sea.kelp.opacity(0.6) }
        if i == c { return Sea.coral.opacity(0.6) }
        return Sea.stroke.opacity(0.25)
    }

    private func optionTextColor(_ i: Int, _ q: QuizQuestion) -> Color {
        guard chosen != nil else { return Sea.ink }
        return i == q.answer ? Sea.ink : Sea.inkSoft
    }

    private var resultScreen: some View {
        VStack(spacing: 18) {
            Spacer()
            ProgressRing(progress: Double(score) / Double(max(1, questions.count)),
                         size: 132, lineWidth: 12,
                         color: score >= 8 ? Sea.gold : Sea.aqua)
            Text("\(score) of \(questions.count) correct")
                .font(.belowTitle(24)).foregroundColor(Sea.ink)
            Text(verdict)
                .font(.belowBody(14)).foregroundColor(Sea.inkSoft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Pill(text: "+\(score * XPAward.quiz) XP", color: Sea.gold)
            Spacer()
            PrimaryButton(title: "Play again") {
                questions = QuizEngine.round(seed: store.quizRounds)
                index = 0; chosen = nil; score = 0; finished = false
            }
            Button { presentation.wrappedValue.dismiss() } label: {
                Text("Done").font(.belowBody(15, .semibold)).foregroundColor(Sea.inkSoft)
                    .padding(.top, 6)
            }
            Spacer().frame(height: 20)
        }
        .padding(.horizontal, 26)
        .frame(maxWidth: Adaptive.contentWidth)
    }

    private var verdict: String {
        switch score {
        case 10:     return "A perfect round. You know this ocean."
        case 8...9:  return "Strong — only a couple slipped past."
        case 5...7:  return "A solid showing. The guides will fill the gaps."
        default:     return "Plenty left to discover. Try a few guides, then come back."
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
        .padding(.trailing, 20).padding(.top, 14)
    }
}
