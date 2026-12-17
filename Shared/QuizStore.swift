import Foundation

final class QuizStore {
    static let shared = QuizStore()

    private let defaults: UserDefaults
    private let stateKey = "pitchlab.quiz.state.v2"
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
            intonationPreset: .single15,
            intervalStyle: .ascending,
            chordStyle: .block,
            staffClefMode: .treble,
            beginnerOnly: true,
            wrongWeights: [:]
        )
        let initial = QuizState(
            mode: .intonation,
            modePage: 0,
            intonationPreset: .single15,
            intervalStyle: .ascending,
            chordStyle: .block,
            staffClefMode: .treble,
            timbre: .piano,
            beginnerOnly: true,
            wrongWeights: [:],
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
        state.currentQuestion = makeQuestion(for: state)
        saveState(state)
        return state
    }

    @discardableResult
    func toggleModePage() -> QuizState {
        var state = loadState()
        state.modePage = (state.modePage + 1) % ExerciseMode.pageCount
        let firstInPage = ExerciseMode.modes(forPage: state.modePage).first ?? .intonation
        state.mode = firstInPage
        state.selectedIndex = nil
        state.currentQuestion = makeQuestion(for: state)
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
        let key = state.currentQuestion.topicKey
        if index == state.currentQuestion.correctIndex {
            state.todayCorrect += 1
            state.streak += 1
            if let existing = state.wrongWeights[key] {
                let updated = existing - 1
                if updated <= 0 {
                    state.wrongWeights.removeValue(forKey: key)
                } else {
                    state.wrongWeights[key] = updated
                }
            }
        } else {
            state.streak = 0
            let current = state.wrongWeights[key, default: 0]
            state.wrongWeights[key] = min(6, current + 2)
        }
        saveState(state)
        return state
    }

    @discardableResult
    func nextQuestion() -> QuizState {
        var state = loadState()
        state.selectedIndex = nil
        state.currentQuestion = makeQuestion(for: state)
        saveState(state)
        return state
    }

    @discardableResult
    func cycleSetting() -> QuizState {
        var state = loadState()
        switch state.mode {
        case .intonation:
            state.intonationPreset = state.intonationPreset.next
        case .interval:
            state.intervalStyle = state.intervalStyle.next
        case .chord, .inversion:
            state.chordStyle = state.chordStyle.toggled
        case .staff:
            state.staffClefMode = state.staffClefMode.next
        default:
            return state
        }
        state.selectedIndex = nil
        state.currentQuestion = makeQuestion(for: state)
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

    @discardableResult
    func toggleBeginnerOnly() -> QuizState {
        var state = loadState()
        state.beginnerOnly.toggle()
        state.selectedIndex = nil
        state.currentQuestion = makeQuestion(for: state)
        saveState(state)
        return state
    }

    private func makeQuestion(for state: QuizState) -> QuizQuestion {
        QuizEngine.generateQuestion(
            mode: state.mode,
            intonationPreset: state.intonationPreset,
            intervalStyle: state.intervalStyle,
            chordStyle: state.chordStyle,
            staffClefMode: state.staffClefMode,
            beginnerOnly: state.beginnerOnly,
            wrongWeights: state.wrongWeights
        )
    }

    private func persistUnlocked(_ state: QuizState) {
        if let data = try? JSONEncoder().encode(state) {
            defaults.set(data, forKey: stateKey)
        }
    }
}
