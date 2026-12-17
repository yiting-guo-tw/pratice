import Foundation

enum ExerciseMode: String, Codable, CaseIterable, Identifiable {
    case intonation
    case interval
    case chord
    case staff
    case degree
    case scale
    case progression
    case keyboard

    var id: String { rawValue }

    var shortTitle: String {
        switch self {
        case .intonation:  return "音準"
        case .interval:    return "音程"
        case .chord:       return "和弦"
        case .staff:       return "識譜"
        case .degree:      return "級數"
        case .scale:       return "音階"
        case .progression: return "進行"
        case .keyboard:    return "鍵盤"
        }
    }

    var fullTitle: String {
        switch self {
        case .intonation:  return "音準微調判斷"
        case .interval:    return "音程聽辨"
        case .chord:       return "和弦性質聽辨"
        case .staff:       return "五線譜識譜與調號"
        case .degree:      return "功能級數（相對音高）"
        case .scale:       return "音階與調式聽辨"
        case .progression: return "和弦進行聽辨"
        case .keyboard:    return "鋼琴鍵盤辨識"
        }
    }

    var page: Int {
        switch self {
        case .intonation, .interval, .chord, .staff:
            return 0
        case .degree, .scale, .progression, .keyboard:
            return 1
        }
    }

    static func modes(forPage page: Int) -> [ExerciseMode] {
        page == 0
            ? [.intonation, .interval, .chord, .staff]
            : [.degree, .scale, .progression, .keyboard]
    }
}

enum IntonationDifficulty: Int, Codable, CaseIterable {
    case easy = 30
    case medium = 15
    case hard = 8
    case pro = 5

    var label: String { "±\(rawValue)¢" }

    var next: IntonationDifficulty {
        switch self {
        case .easy:   return .medium
        case .medium: return .hard
        case .hard:   return .pro
        case .pro:    return .easy
        }
    }
}

enum IntervalPlayStyle: String, Codable {
    case ascending
    case harmonic

    var label: String {
        self == .ascending ? "上行" : "和聲"
    }

    var toggled: IntervalPlayStyle {
        self == .ascending ? .harmonic : .ascending
    }
}

enum ChordPlayStyle: String, Codable {
    case block
    case arpeggio

    var label: String {
        self == .block ? "柱式" : "琶音"
    }

    var toggled: ChordPlayStyle {
        self == .block ? .arpeggio : .block
    }
}

enum ToneTimbre: String, Codable {
    case piano
    case sine

    var label: String {
        self == .piano ? "鋼琴" : "正弦"
    }

    var toggled: ToneTimbre {
        self == .piano ? .sine : .piano
    }
}

struct AudioNoteEvent: Codable, Hashable {
    let f: [Double] // Frequencies in Hz
    let s: Double   // Start time in seconds
    let d: Double   // Duration in seconds
}

enum VisualHintKind: String, Codable {
    case none
    case intonation
    case staffNote
    case keySignature
    case keyboard
    case label
}

struct VisualHint: Codable, Hashable {
    var kind: VisualHintKind
    var title: String = ""
    var subtitle: String = ""
    var refHz: Double = 440.0
    var centsHint: Int = 15
    var staffStep: Int = 0
    var staffAccidental: Int = 0
    var keySigCount: Int = 0
    var keySigIsSharp: Bool = true
    var highlightedMidis: [Int] = []

    static let none = VisualHint(kind: .none)

    static func intonation(refNote: String, refHz: Double, centsHint: Int) -> VisualHint {
        VisualHint(kind: .intonation, title: refNote, refHz: refHz, centsHint: centsHint)
    }

    static func staffNote(step: Int, accidental: Int) -> VisualHint {
        VisualHint(kind: .staffNote, staffStep: step, staffAccidental: accidental)
    }

    static func keySignature(count: Int, isSharp: Bool) -> VisualHint {
        VisualHint(kind: .keySignature, keySigCount: count, keySigIsSharp: isSharp)
    }

    static func keyboard(midis: [Int]) -> VisualHint {
        VisualHint(kind: .keyboard, highlightedMidis: midis)
    }

    static func label(title: String, subtitle: String) -> VisualHint {
        VisualHint(kind: .label, title: title, subtitle: subtitle)
    }
}

struct QuizQuestion: Codable, Hashable {
    let id: String
    let mode: ExerciseMode
    let promptTitle: String
    let promptSubtitle: String
    let visual: VisualHint
    let options: [String]
    let correctIndex: Int
    let explanation: String
    let audioPayload: String
    let referenceAudioPayload: String?
    let referenceButtonLabel: String?
}

struct QuizState: Codable, Hashable {
    var mode: ExerciseMode
    var modePage: Int
    var intonationDifficulty: IntonationDifficulty
    var intervalStyle: IntervalPlayStyle
    var chordStyle: ChordPlayStyle
    var timbre: ToneTimbre
    var currentQuestion: QuizQuestion
    var selectedIndex: Int?
    var streak: Int
    var todayCorrect: Int
    var todayTotal: Int
    var lastDateKey: String

    var isAnswered: Bool { selectedIndex != nil }

    var accuracyPercent: Int {
        guard todayTotal > 0 else { return 0 }
        return Int(round(Double(todayCorrect) / Double(todayTotal) * 100.0))
    }

    var contextualSettingLabel: String? {
        switch mode {
        case .intonation: return intonationDifficulty.label
        case .interval:   return intervalStyle.label
        case .chord:      return chordStyle.label
        default:          return nil
        }
    }
}
