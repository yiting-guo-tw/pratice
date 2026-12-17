import Foundation
import AppIntents
import WidgetKit

struct PlayQuizAudioIntent: AudioPlaybackIntent {
    static var title: LocalizedStringResource = "播放樂理練習音頻"
    static var description = IntentDescription("在背景合成並播放目前題目的音準、音程或和弦音頻。")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "音頻資料")
    var payload: String

    @Parameter(title: "音色")
    var timbre: String

    init() {
        self.payload = "[]"
        self.timbre = ToneTimbre.piano.rawValue
    }

    init(payload: String, timbre: ToneTimbre) {
        self.payload = payload
        self.timbre = timbre.rawValue
    }

    func perform() async throws -> some IntentResult {
        await ToneAudioPlayer.shared.playEncodedPayload(payload, timbreRaw: timbre)
        return .result()
    }
}

struct SelectModeIntent: AppIntent {
    static var title: LocalizedStringResource = "切換練習模式"
    static var openAppWhenRun: Bool = false

    @Parameter(title: "模式")
    var modeRaw: String

    init() {
        self.modeRaw = ExerciseMode.intonation.rawValue
    }

    init(mode: ExerciseMode) {
        self.modeRaw = mode.rawValue
    }

    func perform() async throws -> some IntentResult {
        if let mode = ExerciseMode(rawValue: modeRaw) {
            QuizStore.shared.selectMode(mode)
            WidgetCenter.shared.reloadAllTimelines()
        }
        return .result()
    }
}

struct ToggleModePageIntent: AppIntent {
    static var title: LocalizedStringResource = "切換更多模式"
    static var openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        QuizStore.shared.toggleModePage()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct SubmitAnswerIntent: AppIntent {
    static var title: LocalizedStringResource = "送出答案"
    static var openAppWhenRun: Bool = false

    @Parameter(title: "選項索引")
    var choiceIndex: Int

    init() {
        self.choiceIndex = 0
    }

    init(choiceIndex: Int) {
        self.choiceIndex = choiceIndex
    }

    func perform() async throws -> some IntentResult {
        QuizStore.shared.submitAnswer(choiceIndex)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct NextQuestionIntent: AppIntent {
    static var title: LocalizedStringResource = "下一題"
    static var openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        QuizStore.shared.nextQuestion()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct CycleSettingIntent: AppIntent {
    static var title: LocalizedStringResource = "切換難度或播放方式"
    static var openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        QuizStore.shared.cycleSetting()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct ToggleTimbreIntent: AppIntent {
    static var title: LocalizedStringResource = "切換音色"
    static var openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        QuizStore.shared.toggleTimbre()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct ToggleBeginnerModeIntent: AppIntent {
    static var title: LocalizedStringResource = "切換新手或全範圍"
    static var openAppWhenRun: Bool = false

    init() {}

    func perform() async throws -> some IntentResult {
        QuizStore.shared.toggleBeginnerOnly()
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}
