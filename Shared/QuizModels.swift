import Foundation

enum ExerciseMode: String, Codable, CaseIterable, Identifiable {
    case intonation
    case interval
    case chord
    case staff
    case degree
    case melody
    case inversion
    case progression
    case scale
    case keyboard

    var id: String { rawValue }

    static let pageCount = 3

    var shortTitle: String {
        switch self {
        case .intonation:  return "音準"
        case .interval:    return "音程"
        case .chord:       return "和弦"
        case .staff:       return "識譜"
        case .degree:      return "級數"
        case .melody:      return "旋律"
        case .inversion:   return "轉位"
        case .progression: return "進行"
        case .scale:       return "音階"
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
        case .melody:      return "短旋律聽寫（3 音）"
        case .inversion:   return "和弦轉位辨識"
        case .progression: return "和弦進行聽辨"
        case .scale:       return "音階與調式聽辨"
        case .keyboard:    return "鋼琴鍵盤辨識"
        }
    }

    var page: Int {
        switch self {
        case .intonation, .interval, .chord, .staff:
            return 0
        case .degree, .melody, .inversion, .progression:
            return 1
        case .scale, .keyboard:
            return 2
        }
    }

    static func modes(forPage page: Int) -> [ExerciseMode] {
        switch page {
        case 0:  return [.intonation, .interval, .chord, .staff]
        case 1:  return [.degree, .melody, .inversion, .progression]
        default: return [.scale, .keyboard]
        }
    }
}

enum IntonationPreset: String, Codable, CaseIterable {
    case single30
    case single15
    case single8
    case single5
    case fifth15
    case fifth8

    var cents: Int {
        switch self {
        case .single30: return 30
        case .single15, .fifth15: return 15
        case .single8, .fifth8:   return 8
        case .single5:  return 5
        }
    }

    var isHarmonicFifth: Bool {
        self == .fifth15 || self == .fifth8
    }

    var label: String {
        switch self {
        case .single30: return "單音±30¢"
        case .single15: return "單音±15¢"
        case .single8:  return "單音±8¢"
        case .single5:  return "單音±5¢"
        case .fifth15:  return "五度±15¢"
        case .fifth8:   return "五度±8¢"
        }
    }

    var next: IntonationPreset {
        let all = Self.allCases
        guard let idx = all.firstIndex(of: self) else { return .single15 }
        return all[(idx + 1) % all.count]
    }
}

enum IntervalPlayStyle: String, Codable {
    case ascending
    case descending
    case harmonic

    var label: String {
        switch self {
        case .ascending:  return "上行"
        case .descending: return "下行"
        case .harmonic:   return "和聲"
        }
    }

    var next: IntervalPlayStyle {
        switch self {
        case .ascending:  return .descending
        case .descending: return .harmonic
        case .harmonic:   return .ascending
        }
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

enum StaffClef: String, Codable {
    case treble
    case bass
}

enum StaffClefMode: String, Codable {
    case treble
    case bass
    case keySig
    case mixed

    var label: String {
        switch self {
        case .treble: return "高音譜"
        case .bass:   return "低音譜"
        case .keySig: return "調號"
        case .mixed:  return "綜合"
        }
    }

    var next: StaffClefMode {
        switch self {
        case .treble: return .bass
        case .bass:   return .keySig
        case .keySig: return .mixed
        case .mixed:  return .treble
        }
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
    var staffClef: StaffClef = .treble
    var keySigCount: Int = 0
    var keySigIsSharp: Bool = true
    var highlightedMidis: [Int] = []

    static let none = VisualHint(kind: .none)

    static func intonation(refNote: String, refHz: Double, centsHint: Int, subtitle: String = "測試音誤差") -> VisualHint {
        VisualHint(kind: .intonation, title: refNote, subtitle: subtitle, refHz: refHz, centsHint: centsHint)
    }

    static func staffNote(step: Int, accidental: Int, clef: StaffClef) -> VisualHint {
        VisualHint(kind: .staffNote, staffStep: step, staffAccidental: accidental, staffClef: clef)
    }

    static func keySignature(count: Int, isSharp: Bool) -> VisualHint {
        VisualHint(kind: .keySignature, staffClef: .treble, keySigCount: count, keySigIsSharp: isSharp)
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
    let topicKey: String
    let promptTitle: String
    let promptSubtitle: String
    let beginnerTip: String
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
    var intonationPreset: IntonationPreset
    var intervalStyle: IntervalPlayStyle
    var chordStyle: ChordPlayStyle
    var staffClefMode: StaffClefMode
    var timbre: ToneTimbre
    var beginnerOnly: Bool
    var wrongWeights: [String: Int]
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
        case .intonation: return intonationPreset.label
        case .interval:   return intervalStyle.label
        case .chord:      return chordStyle.label
        case .inversion:  return chordStyle.label
        case .staff:      return staffClefMode.label
        default:          return nil
        }
    }
}
