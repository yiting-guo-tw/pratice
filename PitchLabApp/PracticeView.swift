import SwiftUI

struct PracticeView: View {
    @State private var quizState: QuizState = QuizStore.shared.loadState()
    @State private var isPlayingAudio: Bool = false
    @State private var showTip: Bool = false

    private var question: QuizQuestion { quizState.currentQuestion }
    private var isAdaptiveReview: Bool {
        quizState.wrongWeights[question.topicKey, default: 0] > 0
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    // Stats bar
                    HStack(spacing: 10) {
                        statCard(title: "連勝", value: "🔥 \(quizState.streak)", color: .orange)
                        statCard(title: "今日答題", value: "\(quizState.todayCorrect)/\(quizState.todayTotal)", color: .indigo)
                        statCard(title: "正確率", value: quizState.todayTotal > 0 ? "\(quizState.accuracyPercent)%" : "--", color: .teal)
                    }

                    // Mode picker (all 10 modes: 5 x 2 grid)
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 5), spacing: 6) {
                        ForEach(ExerciseMode.allCases) { m in
                            Button {
                                showTip = false
                                quizState = QuizStore.shared.selectMode(m)
                            } label: {
                                Text(m.shortTitle)
                                    .font(.caption.weight(quizState.mode == m ? .bold : .medium))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(
                                        quizState.mode == m ? Color.indigo : Color.primary.opacity(0.07),
                                        in: RoundedRectangle(cornerRadius: 9)
                                    )
                                    .foregroundStyle(quizState.mode == m ? .white : .primary)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // Question Card
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 6) {
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text(question.promptTitle)
                                        .font(.headline)
                                    if isAdaptiveReview {
                                        Text("重點複習")
                                            .font(.caption2.bold())
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.orange.opacity(0.18), in: Capsule())
                                            .foregroundStyle(.orange)
                                    }
                                }
                                Text(question.promptSubtitle)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                        }

                        // Controls bar: contextual setting + beginner scope + timbre + beginner tip toggle
                        HStack(spacing: 6) {
                            if let label = quizState.contextualSettingLabel {
                                Button {
                                    showTip = false
                                    quizState = QuizStore.shared.cycleSetting()
                                } label: {
                                    Text(label)
                                        .font(.caption.bold())
                                        .padding(.horizontal, 9)
                                        .padding(.vertical, 5)
                                        .background(Color.indigo.opacity(0.15), in: Capsule())
                                        .foregroundStyle(.indigo)
                                }
                                .buttonStyle(.plain)
                            }

                            Button {
                                showTip = false
                                quizState = QuizStore.shared.toggleBeginnerOnly()
                            } label: {
                                Text(quizState.beginnerOnly ? "新手範圍" : "全部題庫")
                                    .font(.caption.bold())
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 5)
                                    .background(
                                        quizState.beginnerOnly ? Color.teal.opacity(0.18) : Color.primary.opacity(0.08),
                                        in: Capsule()
                                    )
                                    .foregroundStyle(quizState.beginnerOnly ? .teal : .secondary)
                            }
                            .buttonStyle(.plain)

                            Button {
                                quizState = QuizStore.shared.toggleTimbre()
                            } label: {
                                Text(quizState.timbre.label)
                                    .font(.caption.weight(.medium))
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 5)
                                    .background(Color.primary.opacity(0.08), in: Capsule())
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)

                            Spacer()

                            Button {
                                withAnimation(.easeInOut(duration: 0.18)) {
                                    showTip.toggle()
                                }
                            } label: {
                                Label("白話提示", systemImage: showTip ? "questionmark.circle.fill" : "questionmark.circle")
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(.indigo)
                            }
                            .buttonStyle(.plain)
                        }

                        if showTip {
                            Text("💡 \(question.beginnerTip)")
                                .font(.caption)
                                .foregroundStyle(.primary)
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.indigo.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
                        }

                        QuestionVisualView(visual: question.visual, compact: false)

                        // Audio buttons
                        HStack(spacing: 10) {
                            Button {
                                playAudio(payload: question.audioPayload)
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: isPlayingAudio ? "waveform" : "play.fill")
                                    Text(quizState.isAnswered ? "重聽對照" : "播放題目")
                                        .fontWeight(.semibold)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.indigo, in: RoundedRectangle(cornerRadius: 12))
                                .foregroundStyle(.white)
                            }
                            .buttonStyle(.plain)

                            if let refPayload = question.referenceAudioPayload,
                               let refLabel = question.referenceButtonLabel {
                                Button {
                                    playAudio(payload: refPayload)
                                } label: {
                                    HStack(spacing: 5) {
                                        Image(systemName: "music.note")
                                        Text(refLabel)
                                            .fontWeight(.semibold)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .background(Color.indigo.opacity(0.14), in: RoundedRectangle(cornerRadius: 12))
                                    .foregroundStyle(.indigo)
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        // Answer choices
                        let columns = (question.options.count == 3)
                            ? Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)
                            : Array(repeating: GridItem(.flexible(), spacing: 10), count: 2)

                        LazyVGrid(columns: columns, spacing: 10) {
                            ForEach(0..<question.options.count, id: \.self) { idx in
                                Button {
                                    if !quizState.isAnswered {
                                        quizState = QuizStore.shared.submitAnswer(idx)
                                    }
                                } label: {
                                    Text(question.options[idx])
                                        .font(.subheadline.bold())
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.8)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 14)
                                        .background(optionBackground(for: idx), in: RoundedRectangle(cornerRadius: 12))
                                        .foregroundStyle(optionForeground(for: idx))
                                }
                                .buttonStyle(.plain)
                                .disabled(quizState.isAnswered)
                            }
                        }

                        // Explanation & Next button
                        if quizState.isAnswered {
                            let isCorrect = (quizState.selectedIndex == question.correctIndex)
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(spacing: 6) {
                                    Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                                        .foregroundStyle(isCorrect ? .green : .red)
                                    Text(isCorrect ? "答對了！" : "答錯 · 正解：\(question.options[question.correctIndex])")
                                        .font(.subheadline.bold())
                                        .foregroundStyle(isCorrect ? .green : .red)
                                }
                                Text(question.explanation)
                                    .font(.caption)
                                    .foregroundStyle(.primary)

                                Button {
                                    showTip = false
                                    quizState = QuizStore.shared.nextQuestion()
                                    playAudio(payload: quizState.currentQuestion.audioPayload)
                                } label: {
                                    HStack {
                                        Text("下一題並自動播音")
                                            .fontWeight(.bold)
                                        Image(systemName: "arrow.right")
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 11)
                                    .background(isCorrect ? Color.green : Color.orange, in: RoundedRectangle(cornerRadius: 11))
                                    .foregroundStyle(.white)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(12)
                            .background((isCorrect ? Color.green : Color.red).opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    .padding(16)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
                }
                .padding()
            }
            .navigationTitle("PitchLab 即時練耳")
            .onDisappear {
                ToneAudioPlayer.shared.stop()
            }
        }
    }

    private func statCard(title: String, value: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline.monospacedDigit())
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
    }

    private func optionBackground(for idx: Int) -> Color {
        guard let selected = quizState.selectedIndex else {
            return Color.primary.opacity(0.07)
        }
        if idx == question.correctIndex {
            return Color.green
        }
        if idx == selected {
            return Color.red
        }
        return Color.primary.opacity(0.05)
    }

    private func optionForeground(for idx: Int) -> Color {
        guard let selected = quizState.selectedIndex else {
            return .primary
        }
        if idx == question.correctIndex || idx == selected {
            return .white
        }
        return .secondary
    }

    private func playAudio(payload: String) {
        let timbre = quizState.timbre
        Task {
            isPlayingAudio = true
            await ToneAudioPlayer.shared.playEncodedPayload(payload, timbreRaw: timbre.rawValue)
            isPlayingAudio = false
        }
    }
}
