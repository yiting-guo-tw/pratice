import Foundation

final class QuizStore {
    static let shared = QuizStore()

    private let defaults: UserDefaults
    private let stateKey = "pitchlab.quiz.state.v1"
    private let lock = NSLock()

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    private static func todayKey() -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    func loadState() -> QuizState {
        lock.lock()
        defer { lock.unlock() }

        let today = Self.todayKey()
        if let data = defaults.data(forKey: stateKey),
           var decoded = try? JSONDecoder().decode(QuizState.self, from: data) {
            if decoded.lastDateKey != today {
                decoded.todayCorrect = 0
                decoded.todayTotal = 0
                decoded.lastDateKey = today
                persistUnlocked(decoded)
            }
            return decoded
        }

        let initialQuestion = QuizEngine.generateQuestion(
            mode: .intonation,
            intonationDifficulty: .medium,
            intervalStyle: .ascending,
            chordStyle: .block
        )
        let initial = QuizState(
            mode: .intonation,
            modePage: 0,
            intonationDifficulty: .medium,
            intervalStyle: .ascending,
            chordStyle: .block,
            timbre: .piano,
            currentQuestion: initialQuestion,
            selectedIndex: nil,
            streak: 0,
            todayCorrect: 0,
            todayTotal: 0,
            lastDateKey: today
        )
        persistUnlocked(initial)
        return initial
    }

    func saveState(_ state: QuizState) {
        lock.lock()
        defer { lock.unlock() }
        persistUnlocked(state)
    }

    @discardableResult
    func selectMode(_ mode: ExerciseMode) -> QuizState {
        var state = loadState()
        state.mode = mode
        state.modePage = mode.page
        state.selectedIndex = nil
        state.currentQuestion = QuizEngine.generateQuestion(
            mode: state.mode,
            intonationDifficulty: state.intonationDifficulty,
            intervalStyle: state.intervalStyle,
            chordStyle: state.chordStyle
        )
        saveState(state)
        return state
    }

    @discardableResult
    func toggleModePage() -> QuizState {
        var state = loadState()
        state.modePage = (state.modePage == 0) ? 1 : 0
        let firstInPage = ExerciseMode.modes(forPage: state.modePage).first ?? .intonation
        state.mode = firstInPage
        state.selectedIndex = nil
        state.currentQuestion = QuizEngine.generateQuestion(
            mode: state.mode,
            intonationDifficulty: state.intonationDifficulty,
            intervalStyle: state.intervalStyle,
            chordStyle: state.chordStyle
        )
        saveState(state)
        return state
    }

    @discardableResult
    func submitAnswer(_ index: Int) -> QuizState {
        var state = loadState()
        guard state.selectedIndex == nil else { return state }
        guard index >= 0 && index < state.currentQuestion.options.count else { return state }

        state.selectedIndex = index
        state.todayTotal += 1
        if index == state.currentQuestion.correctIndex {
            state.todayCorrect += 1
            state.streak += 1
        } else {
            state.streak = 0
        }
        saveState(state)
        return state
    }

    @discardableResult
    func nextQuestion() -> QuizState {
        var state = loadState()
        state.selectedIndex = nil
        state.currentQuestion = QuizEngine.generateQuestion(
            mode: state.mode,
            intonationDifficulty: state.intonationDifficulty,
            intervalStyle: state.intervalStyle,
            chordStyle: state.chordStyle
        )
        saveState(state)
        return state
    }

    @discardableResult
    func cycleSetting() -> QuizState {
        var state = loadState()
        switch state.mode {
        case .intonation:
            state.intonationDifficulty = state.intonationDifficulty.next
        case .interval:
            state.intervalStyle = state.intervalStyle.toggled
        case .chord:
            state.chordStyle = state.chordStyle.toggled
        default:
            return state
        }
        state.selectedIndex = nil
        state.currentQuestion = QuizEngine.generateQuestion(
            mode: state.mode,
            intonationDifficulty: state.intonationDifficulty,
            intervalStyle: state.intervalStyle,
            chordStyle: state.chordStyle
        )
        saveState(state)
        return state
    }

    @discardableResult
    func toggleTimbre() -> QuizState {
        var state = loadState()
        state.timbre = state.timbre.toggled
        saveState(state)
        return state
    }

    private func persistUnlocked(_ state: QuizState) {
        if let data = try? JSONEncoder().encode(state) {
            defaults.set(data, forKey: stateKey)
        }
    }
}
