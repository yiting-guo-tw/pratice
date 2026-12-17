import WidgetKit
import SwiftUI
import AppIntents

struct PitchLabEntry: TimelineEntry {
    let date: Date
    let state: QuizState
}

struct PitchLabTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> PitchLabEntry {
        PitchLabEntry(date: Date(), state: QuizStore.shared.loadState())
    }

    func getSnapshot(in context: Context, completion: @escaping (PitchLabEntry) -> Void) {
        completion(PitchLabEntry(date: Date(), state: QuizStore.shared.loadState()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PitchLabEntry>) -> Void) {
        let state = QuizStore.shared.loadState()
        let entry = PitchLabEntry(date: Date(), state: state)
        let nextRefresh = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date().addingTimeInterval(3600)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

struct PitchLabInteractiveWidget: Widget {
    let kind: String = "PitchLabInteractiveWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PitchLabTimelineProvider()) { entry in
            PitchLabWidgetRootView(entry: entry)
        }
        .configurationDisplayName("PitchLab 樂理與音準練習")
        .description("免開 App，直接在桌面播音練音準、音程、和弦、級數、音階與五線譜。")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

struct PitchLabWidgetRootView: View {
    @Environment(\.widgetFamily) private var family
    let entry: PitchLabEntry

    var body: some View {
        Group {
            switch family {
            case .systemLarge:
                LargeWidgetView(state: entry.state)
            default:
                MediumWidgetView(state: entry.state)
            }
        }
        .containerBackground(for: .widget) {
            LinearGradient(
                colors: [
                    Color.indigo.opacity(0.14),
                    Color(.systemBackground)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

// MARK: - Large (4x4) Widget View

private struct LargeWidgetView: View {
    let state: QuizState

    private var question: QuizQuestion { state.currentQuestion }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Row 1: 4 mode pills + page switch + streak
            HStack(spacing: 4) {
                ForEach(ExerciseMode.modes(forPage: state.modePage)) { m in
                    Button(intent: SelectModeIntent(mode: m)) {
                        Text(m.shortTitle)
                            .font(.caption2.weight(state.mode == m ? .bold : .medium))
                            .lineLimit(1)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 4)
                            .background(
                                state.mode == m ? Color.indigo : Color.primary.opacity(0.08),
                                in: Capsule()
                            )
                            .foregroundStyle(state.mode == m ? .white : .primary)
                    }
                    .buttonStyle(.plain)
                }

                Button(intent: ToggleModePageIntent()) {
                    Image(systemName: "ellipsis")
                        .font(.caption2.bold())
                        .padding(.horizontal, 6)
                        .padding(.vertical, 5)
                        .background(Color.primary.opacity(0.08), in: Capsule())
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)

                Spacer(minLength: 2)

                HStack(spacing: 2) {
                    Image(systemName: "flame.fill")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                    Text("\(state.streak)")
                        .font(.caption2.bold().monospacedDigit())
                }
            }

            // Row 2: Title + contextual setting chip + beginner chip + timbre chip + tuner deep-link
            HStack(spacing: 4) {
                Text(question.promptTitle)
                    .font(.caption.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)

                Spacer(minLength: 2)

                if let settingLabel = state.contextualSettingLabel {
                    Button(intent: CycleSettingIntent()) {
                        Text(settingLabel)
                            .font(.caption2.bold())
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(Color.indigo.opacity(0.15), in: Capsule())
                            .foregroundStyle(.indigo)
                    }
                    .buttonStyle(.plain)
                }

                Button(intent: ToggleBeginnerModeIntent()) {
                    Text(state.beginnerOnly ? "新手" : "全題")
                        .font(.caption2.bold())
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(
                            state.beginnerOnly ? Color.teal.opacity(0.18) : Color.primary.opacity(0.08),
                            in: Capsule()
                        )
                        .foregroundStyle(state.beginnerOnly ? .teal : .secondary)
                }
                .buttonStyle(.plain)

                Button(intent: ToggleTimbreIntent()) {
                    Text(state.timbre.label)
                        .font(.caption2.medium())
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(Color.primary.opacity(0.08), in: Capsule())
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)

                if let tunerURL = URL(string: "pitchwidget://tuner") {
                    Link(destination: tunerURL) {
                        Image(systemName: "mic.fill")
                            .font(.caption2.bold())
                            .padding(5)
                            .background(Color.teal.opacity(0.16), in: Circle())
                            .foregroundStyle(.teal)
                    }
                }
            }

            // Middle visual area
            QuestionVisualView(visual: question.visual, compact: false)

            // Playback controls (AudioPlaybackIntent — plays directly without opening app)
            HStack(spacing: 8) {
                Button(intent: PlayQuizAudioIntent(payload: question.audioPayload, timbre: state.timbre)) {
                    HStack(spacing: 5) {
                        Image(systemName: "play.fill")
                            .font(.caption)
                        Text(state.isAnswered ? "重聽對照" : "播放題目")
                            .font(.caption.bold())
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 7)
                    .background(Color.indigo, in: RoundedRectangle(cornerRadius: 9))
                    .foregroundStyle(.white)
                }
                .buttonStyle(.plain)

                if let refPayload = question.referenceAudioPayload,
                   let refLabel = question.referenceButtonLabel {
                    Button(intent: PlayQuizAudioIntent(payload: refPayload, timbre: state.timbre)) {
                        HStack(spacing: 4) {
                            Image(systemName: "music.note")
                                .font(.caption2)
                            Text(refLabel)
                                .font(.caption.weight(.semibold))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(Color.indigo.opacity(0.14), in: RoundedRectangle(cornerRadius: 9))
                        .foregroundStyle(.indigo)
                    }
                    .buttonStyle(.plain)
                }
            }

            // Bottom answer grid or explanation + Next button
            if state.isAnswered {
                answeredFeedbackSection
            } else {
                answerButtonsSection
            }

            // Footer stats
            HStack {
                Text("今日 \(state.todayCorrect)/\(state.todayTotal)" + (state.todayTotal > 0 ? "（\(state.accuracyPercent)%）" : ""))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(question.promptSubtitle)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }

    @ViewBuilder
    private var answerButtonsSection: some View {
        if question.options.count == 3 {
            HStack(spacing: 6) {
                ForEach(0..<question.options.count, id: \.self) { idx in
                    choiceButton(index: idx, title: question.options[idx])
                }
            }
        } else {
            VStack(spacing: 6) {
                HStack(spacing: 6) {
                    if question.options.count > 0 { choiceButton(index: 0, title: question.options[0]) }
                    if question.options.count > 1 { choiceButton(index: 1, title: question.options[1]) }
                }
                HStack(spacing: 6) {
                    if question.options.count > 2 { choiceButton(index: 2, title: question.options[2]) }
                    if question.options.count > 3 { choiceButton(index: 3, title: question.options[3]) }
                }
            }
        }
    }

    private func choiceButton(index: Int, title: String) -> some View {
        Button(intent: SubmitAnswerIntent(choiceIndex: index)) {
            Text(title)
                .font(.caption.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(Color.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 9))
                .foregroundStyle(.primary)
        }
        .buttonStyle(.plain)
    }

    private var answeredFeedbackSection: some View {
        let isCorrect = (state.selectedIndex == question.correctIndex)
        return VStack(spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundStyle(isCorrect ? .green : .red)
                Text(isCorrect ? "答對了！" : "答錯 · 正解：\(question.options[question.correctIndex])")
                    .font(.caption.bold())
                    .foregroundStyle(isCorrect ? .green : .red)
                    .lineLimit(1)
                Spacer()
            }
            Text(question.explanation)
                .font(.caption2)
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .lineLimit(2)

            Button(intent: NextQuestionIntent()) {
                HStack(spacing: 4) {
                    Text("下一題")
                        .font(.caption.bold())
                    Image(systemName: "arrow.right")
                        .font(.caption2.bold())
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 7)
                .background(isCorrect ? Color.green : Color.orange, in: RoundedRectangle(cornerRadius: 9))
                .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
        }
        .padding(8)
        .background((isCorrect ? Color.green : Color.red).opacity(0.10), in: RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Medium (4x2) Widget View

private struct MediumWidgetView: View {
    let state: QuizState

    private var question: QuizQuestion { state.currentQuestion }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Compact header
            HStack(spacing: 5) {
                Button(intent: ToggleModePageIntent()) {
                    Text(state.mode.shortTitle)
                        .font(.caption2.bold())
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Color.indigo, in: Capsule())
                        .foregroundStyle(.white)
                }
                .buttonStyle(.plain)

                Text(question.promptTitle)
                    .font(.caption.bold())
                    .lineLimit(1)

                Spacer(minLength: 2)

                if let settingLabel = state.contextualSettingLabel {
                    Button(intent: CycleSettingIntent()) {
                        Text(settingLabel)
                            .font(.caption2.bold())
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.indigo.opacity(0.14), in: Capsule())
                            .foregroundStyle(.indigo)
                    }
                    .buttonStyle(.plain)
                }

                Button(intent: PlayQuizAudioIntent(payload: question.audioPayload, timbre: state.timbre)) {
                    HStack(spacing: 3) {
                        Image(systemName: "play.fill")
                            .font(.caption2)
                        Text("播音")
                            .font(.caption2.bold())
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Color.indigo, in: Capsule())
                    .foregroundStyle(.white)
                }
                .buttonStyle(.plain)
            }

            if state.isAnswered {
                let isCorrect = (state.selectedIndex == question.correctIndex)
                VStack(alignment: .leading, spacing: 5) {
                    Text(isCorrect ? "✓ 答對！\(question.explanation)" : "✗ 正解：\(question.options[question.correctIndex]) · \(question.explanation)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(isCorrect ? .green : .red)
                        .lineLimit(2)

                    Button(intent: NextQuestionIntent()) {
                        Text("下一題 →")
                            .font(.caption.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                            .background(isCorrect ? Color.green : Color.orange, in: RoundedRectangle(cornerRadius: 8))
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                }
            } else {
                // Visual hint (compact) for staff/keyboard/intonation
                if question.visual.kind == .staffNote || question.visual.kind == .keySignature || question.visual.kind == .keyboard {
                    QuestionVisualView(visual: question.visual, compact: true)
                } else {
                    Text(question.visual.kind == .intonation ? "基準音 \(question.visual.title)（\(String(format: "%.1f", question.visual.refHz)) Hz）" : question.promptSubtitle)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                // Compact answer row
                HStack(spacing: 5) {
                    ForEach(0..<question.options.count, id: \.self) { idx in
                        Button(intent: SubmitAnswerIntent(choiceIndex: idx)) {
                            Text(question.options[idx])
                                .font(.caption2.bold())
                                .lineLimit(1)
                                .minimumScaleFactor(0.75)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 7)
                                .background(Color.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                                .foregroundStyle(.primary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

private extension Font {
    func medium() -> Font {
        self.weight(.medium)
    }
}
