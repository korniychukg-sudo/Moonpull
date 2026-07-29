import SwiftUI

struct QuizView: View {
    @EnvironmentObject var store: TideStore

    @State private var questions: [QuizQ] = []
    @State private var index = 0
    @State private var selected: Int? = nil
    @State private var locked = false
    @State private var score = 0
    @State private var finished = false
    @State private var started = false

    var body: some View {
        ScrollView {
            ContentColumn {
            VStack(alignment: .leading, spacing: 16) {
                header
                if !started {
                    startCard
                } else if finished {
                    resultCard
                } else {
                    quizCard
                }
                Spacer(minLength: 8)
            }
            .padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 24)
            }
        }
        .background(TideBackground())
        .navigationBarHidden(true)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack { BackChip(); Spacer() }
            VStack(alignment: .leading, spacing: 3) {
                Text("Tide Quiz").font(Tide.serif(28, .bold)).foregroundColor(Tide.foam)
                Text("Ten questions on Moon, Sun and sea.")
                    .font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
            }.frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var startCard: some View {
        TideCard {
            VStack(spacing: 16) {
                ZStack {
                    Circle().fill(Tide.teal.opacity(0.15)).frame(width: 90, height: 90)
                    QuizIcon(size: 48, color: Tide.teal)
                }
                Text("Ready to test the tides?")
                    .font(Tide.rounded(18, .bold)).foregroundColor(Tide.foam)
                Text("A fresh set of ten questions, drawn each day. Earn XP for every correct answer.")
                    .font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
                    .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                if store.bestQuizScore > 0 {
                    Text("Best so far: \(store.bestQuizScore)/10")
                        .font(Tide.rounded(13, .semibold)).foregroundColor(Tide.gold)
                }
                Button(action: begin) { Text("Start quiz") }
                    .buttonStyle(TideButtonStyle(fill: Tide.primary))
            }
            .padding(.vertical, 6)
        }
    }

    private var quizCard: some View {
        let q = questions[index]
        return VStack(spacing: 14) {
            // progress
            HStack(spacing: 6) {
                ForEach(0..<questions.count, id: \.self) { i in
                    Capsule().fill(i <= index ? Tide.teal : Tide.line)
                        .frame(height: 5)
                }
            }
            HStack {
                Text("Question \(index+1) of \(questions.count)")
                    .font(Tide.rounded(12, .semibold)).foregroundColor(Tide.textFaint)
                Spacer()
                Text("Score \(score)").font(Tide.rounded(12, .bold)).foregroundColor(Tide.gold)
            }

            TideCard {
                VStack(alignment: .leading, spacing: 16) {
                    Text(q.q).font(Tide.rounded(18, .bold)).foregroundColor(Tide.foam)
                        .fixedSize(horizontal: false, vertical: true)
                    VStack(spacing: 10) {
                        ForEach(0..<q.options.count, id: \.self) { i in
                            optionButton(q, i)
                        }
                    }
                    if locked {
                        HStack(alignment: .top, spacing: 8) {
                            InfoGlyph(size: 16, color: Tide.teal).padding(.top, 1)
                            Text(q.note).font(Tide.rounded(13)).foregroundColor(Tide.textSoft)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Tide.cardSoft))
                        Button(action: next) {
                            Text(index == questions.count-1 ? "See result" : "Next question")
                        }
                        .buttonStyle(TideButtonStyle(fill: Tide.teal))
                    }
                }
            }
        }
    }

    private func optionButton(_ q: QuizQ, _ i: Int) -> some View {
        let isCorrect = i == q.answer
        let isChosen = selected == i
        var bg = Tide.card
        var border = Tide.line
        var fg = Tide.foam
        if locked {
            if isCorrect { bg = Tide.teal.opacity(0.25); border = Tide.teal; fg = Tide.foam }
            else if isChosen { bg = Tide.coral.opacity(0.22); border = Tide.coral; fg = Tide.foam }
        } else if isChosen { border = Tide.teal }
        return Button(action: { choose(i) }) {
            HStack(spacing: 10) {
                ZStack {
                    Circle().stroke(border, lineWidth: 2).frame(width: 22, height: 22)
                    if locked && isCorrect { CheckGlyph(size: 14, color: Tide.teal) }
                    else if locked && isChosen { CrossGlyph(size: 12, color: Tide.coral) }
                }
                Text(q.options[i]).font(Tide.rounded(15, .medium)).foregroundColor(fg)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14).padding(.vertical, 13)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 14).fill(bg))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(border, lineWidth: 1.5))
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(locked)
    }

    private var resultCard: some View {
        let pct = Double(score)/Double(max(1, questions.count))
        return TideCard {
            VStack(spacing: 16) {
                ZStack {
                    Circle().stroke(Tide.line, lineWidth: 10).frame(width: 130, height: 130)
                    Circle().trim(from: 0, to: CGFloat(pct))
                        .stroke(Tide.teal, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                        .frame(width: 130, height: 130).rotationEffect(.degrees(-90))
                    VStack(spacing: 0) {
                        Text("\(score)").font(Tide.mono(40, .bold)).foregroundColor(Tide.foam)
                        Text("of \(questions.count)").font(Tide.rounded(12)).foregroundColor(Tide.textFaint)
                    }
                }
                Text(resultTitle(score, questions.count))
                    .font(Tide.rounded(20, .bold)).foregroundColor(Tide.teal)
                Text("You earned \(score*4) XP.").font(Tide.rounded(14)).foregroundColor(Tide.textSoft)
                if score == questions.count {
                    Text("A perfect tide — nothing escaped you.")
                        .font(Tide.rounded(13)).foregroundColor(Tide.gold)
                }
                Button(action: begin) { Text("Play again") }
                    .buttonStyle(TideButtonStyle(fill: Tide.primary))
            }
            .padding(.vertical, 6)
        }
    }

    // MARK: logic

    private func begin() {
        questions = QuizBank.dailySet(count: 10)
        index = 0; selected = nil; locked = false; score = 0; finished = false; started = true
    }
    private func choose(_ i: Int) {
        guard !locked else { return }
        selected = i; locked = true
        if i == questions[index].answer { score += 1; Haptics.success(store.hapticsOn) }
        else { Haptics.tap(store.hapticsOn, style: .rigid) }
    }
    private func next() {
        if index == questions.count - 1 {
            finished = true
            store.recordQuiz(score: score, total: questions.count)
        } else {
            index += 1; selected = nil; locked = false
        }
    }
    private func resultTitle(_ s: Int, _ t: Int) -> String {
        let p = Double(s)/Double(t)
        if p == 1 { return "Master of Tides" }
        if p >= 0.7 { return "Well read on the water" }
        if p >= 0.4 { return "Getting your sea legs" }
        return "The tide turns — try again"
    }
}
