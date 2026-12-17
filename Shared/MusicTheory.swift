import Foundation

struct IntervalDef: Hashable {
    let semitones: Int
    let name: String
    let shortName: String
    let mnemonic: String
    let isBeginner: Bool
}

struct ChordDef: Hashable {
    let name: String
    let shortSymbol: String
    let intervals: [Int]
    let formula: String
    let mood: String
    let isBeginner: Bool
}

struct ScaleDef: Hashable {
    let name: String
    let intervals: [Int]
    let description: String
    let isBeginner: Bool
}

struct ProgressionDef: Hashable {
    let name: String
    let roman: String
    let chords: [(degreeOffset: Int, quality: [Int], suffix: String)]
    let isBeginner: Bool

    static func == (lhs: ProgressionDef, rhs: ProgressionDef) -> Bool {
        lhs.roman == rhs.roman
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(roman)
    }
}

struct KeySignatureDef: Hashable {
    let name: String
    let tonicMidi: Int
    let count: Int
    let isSharp: Bool
    let detail: String
    let isBeginner: Bool
}

struct StaffNoteSpec: Hashable {
    let name: String
    let midi: Int
    /// Unified relative step from bottom staff line:
    /// 0 = bottom line, 2 = 2nd line, 4 = middle line, 6 = 4th line, 8 = top line.
    /// -2 = 1st ledger line below, 10 = 1st ledger line above.
    let relativeStep: Int
    let accidental: Int   // -1 = flat, 0 = natural, +1 = sharp
    let isBeginner: Bool
}

struct MelodyPatternDef: Hashable {
    let degrees: [Int] // 1..7 in major scale
    let label: String
    let solfege: String
    let isBeginner: Bool
}

enum MusicTheory {
    static let sharpNoteNames = ["C", "C♯", "D", "D♯", "E", "F", "F♯", "G", "G♯", "A", "A♯", "B"]
    static let flatNoteNames  = ["C", "D♭", "D", "E♭", "E", "F", "G♭", "G", "A♭", "A", "B♭", "B"]
    static let solfegeChromatic = ["Do", "升Do", "Re", "升Re", "Mi", "Fa", "升Fa", "Sol", "升Sol", "La", "升La", "Ti"]

    static let majorDegrees: [(index: Int, semitones: Int, solfege: String, label: String, isBeginner: Bool)] = [
        (1, 0,  "Do",  "1 (Do)",  true),
        (2, 2,  "Re",  "2 (Re)",  true),
        (3, 4,  "Mi",  "3 (Mi)",  true),
        (4, 5,  "Fa",  "4 (Fa)",  true),
        (5, 7,  "Sol", "5 (Sol)", true),
        (6, 9,  "La",  "6 (La)",  false),
        (7, 11, "Ti",  "7 (Ti)",  false)
    ]

    static let intervals: [IntervalDef] = [
        IntervalDef(semitones: 1,  name: "小二度", shortName: "m2", mnemonic: "《大白鯊》緊張漸近音", isBeginner: false),
        IntervalDef(semitones: 2,  name: "大二度", shortName: "M2", mnemonic: "《生日快樂》前兩音", isBeginner: true),
        IntervalDef(semitones: 3,  name: "小三度", shortName: "m3", mnemonic: "《綠袖子》開頭柔和感", isBeginner: true),
        IntervalDef(semitones: 4,  name: "大三度", shortName: "M3", mnemonic: "《兩隻老虎》Do→Mi", isBeginner: true),
        IntervalDef(semitones: 5,  name: "純四度", shortName: "P4", mnemonic: "《結婚進行曲》開頭", isBeginner: true),
        IntervalDef(semitones: 6,  name: "增四／減五", shortName: "TT", mnemonic: "《辛普森家庭》懸疑三全音", isBeginner: false),
        IntervalDef(semitones: 7,  name: "純五度", shortName: "P5", mnemonic: "《小星星》開頭 Do→Sol", isBeginner: true),
        IntervalDef(semitones: 8,  name: "小六度", shortName: "m6", mnemonic: "《愛的羅曼史》抒情跨度", isBeginner: false),
        IntervalDef(semitones: 9,  name: "大六度", shortName: "M6", mnemonic: "《My Bonnie》開頭上跳", isBeginner: false),
        IntervalDef(semitones: 10, name: "小七度", shortName: "m7", mnemonic: "《星際爭霸戰》開頭大跳", isBeginner: false),
        IntervalDef(semitones: 11, name: "大七度", shortName: "M7", mnemonic: "《Take On Me》副歌高跳", isBeginner: false),
        IntervalDef(semitones: 12, name: "純八度", shortName: "P8", mnemonic: "《Over the Rainbow》開頭", isBeginner: true)
    ]

    static let chords: [ChordDef] = [
        ChordDef(name: "大三和弦", shortSymbol: "Maj",  intervals: [0, 4, 7],     formula: "1 - 3 - 5",        mood: "明亮穩定", isBeginner: true),
        ChordDef(name: "小三和弦", shortSymbol: "m",    intervals: [0, 3, 7],     formula: "1 - ♭3 - 5",       mood: "憂鬱柔和", isBeginner: true),
        ChordDef(name: "增三和弦", shortSymbol: "aug",  intervals: [0, 4, 8],     formula: "1 - 3 - ♯5",       mood: "懸疑漂浮", isBeginner: true),
        ChordDef(name: "減三和弦", shortSymbol: "dim",  intervals: [0, 3, 6],     formula: "1 - ♭3 - ♭5",      mood: "緊張迫切", isBeginner: true),
        ChordDef(name: "大七和弦", shortSymbol: "Maj7", intervals: [0, 4, 7, 11], formula: "1 - 3 - 5 - 7",    mood: "夢幻爵士", isBeginner: false),
        ChordDef(name: "屬七和弦", shortSymbol: "7",    intervals: [0, 4, 7, 10], formula: "1 - 3 - 5 - ♭7",   mood: "想解決的張力", isBeginner: false),
        ChordDef(name: "小七和弦", shortSymbol: "m7",   intervals: [0, 3, 7, 10], formula: "1 - ♭3 - 5 - ♭7",  mood: "溫暖都會感", isBeginner: false),
        ChordDef(name: "半減七",   shortSymbol: "m7♭5", intervals: [0, 3, 6, 10], formula: "1 - ♭3 - ♭5 - ♭7", mood: "深沉轉折感", isBeginner: false),
        ChordDef(name: "減七和弦", shortSymbol: "dim7", intervals: [0, 3, 6, 9],  formula: "1 - ♭3 - ♭5 - 𝄫7", mood: "戲劇張力", isBeginner: false)
    ]

    static let scales: [ScaleDef] = [
        ScaleDef(name: "自然大調", intervals: [0, 2, 4, 5, 7, 9, 11, 12], description: "全-全-半-全-全-全-半（明亮）", isBeginner: true),
        ScaleDef(name: "自然小調", intervals: [0, 2, 3, 5, 7, 8, 10, 12], description: "全-半-全-全-半-全-全（哀傷）", isBeginner: true),
        ScaleDef(name: "和聲小調", intervals: [0, 2, 3, 5, 7, 8, 11, 12], description: "自然小調升第七音（異國感）", isBeginner: true),
        ScaleDef(name: "大調五聲", intervals: [0, 2, 4, 7, 9, 12],        description: "Do-Re-Mi-Sol-La（國風／流行）", isBeginner: true),
        ScaleDef(name: "旋律小調", intervals: [0, 2, 3, 5, 7, 9, 11, 12], description: "自然小調升六、七音", isBeginner: false),
        ScaleDef(name: "Dorian",   intervals: [0, 2, 3, 5, 7, 9, 10, 12], description: "自然小調升第六音（爵士放克）", isBeginner: false),
        ScaleDef(name: "Phrygian", intervals: [0, 1, 3, 5, 7, 8, 10, 12], description: "自然小調降第二音（西班牙風）", isBeginner: false),
        ScaleDef(name: "Lydian",   intervals: [0, 2, 4, 6, 7, 9, 11, 12], description: "自然大調升第四音（奇幻明亮）", isBeginner: false),
        ScaleDef(name: "Mixolydian", intervals: [0, 2, 4, 5, 7, 9, 10, 12], description: "自然大調降第七音（藍調搖滾）", isBeginner: false)
    ]

    static let progressions: [ProgressionDef] = [
        ProgressionDef(
            name: "I - V - vi - IV",
            roman: "I - V - vi - IV",
            chords: [(0, [0,4,7], ""), (7, [0,4,7], ""), (9, [0,3,7], "m"), (5, [0,4,7], "")],
            isBeginner: true
        ),
        ProgressionDef(
            name: "I - IV - V - I",
            roman: "I - IV - V - I",
            chords: [(0, [0,4,7], ""), (5, [0,4,7], ""), (7, [0,4,7], ""), (0, [0,4,7], "")],
            isBeginner: true
        ),
        ProgressionDef(
            name: "I - vi - IV - V",
            roman: "I - vi - IV - V",
            chords: [(0, [0,4,7], ""), (9, [0,3,7], "m"), (5, [0,4,7], ""), (7, [0,4,7], "")],
            isBeginner: true
        ),
        ProgressionDef(
            name: "vi - IV - I - V",
            roman: "vi - IV - I - V",
            chords: [(9, [0,3,7], "m"), (5, [0,4,7], ""), (0, [0,4,7], ""), (7, [0,4,7], "")],
            isBeginner: true
        ),
        ProgressionDef(
            name: "ii - V - I - vi",
            roman: "ii - V - I - vi",
            chords: [(2, [0,3,7], "m"), (7, [0,4,7], ""), (0, [0,4,7], ""), (9, [0,3,7], "m")],
            isBeginner: false
        ),
        ProgressionDef(
            name: "I - IV - vi - V",
            roman: "I - IV - vi - V",
            chords: [(0, [0,4,7], ""), (5, [0,4,7], ""), (9, [0,3,7], "m"), (7, [0,4,7], "")],
            isBeginner: false
        )
    ]

    static let keySignatures: [KeySignatureDef] = [
        KeySignatureDef(name: "C 大調 / Am",  tonicMidi: 60, count: 0, isSharp: true,  detail: "無升降記號", isBeginner: true),
        KeySignatureDef(name: "G 大調 / Em",  tonicMidi: 67, count: 1, isSharp: true,  detail: "1 升（F♯）", isBeginner: true),
        KeySignatureDef(name: "D 大調 / Bm",  tonicMidi: 62, count: 2, isSharp: true,  detail: "2 升（F♯ C♯）", isBeginner: true),
        KeySignatureDef(name: "F 大調 / Dm",  tonicMidi: 65, count: 1, isSharp: false, detail: "1 降（B♭）", isBeginner: true),
        KeySignatureDef(name: "B♭ 大調 / Gm", tonicMidi: 70, count: 2, isSharp: false, detail: "2 降（B♭ E♭）", isBeginner: true),
        KeySignatureDef(name: "A 大調 / F♯m", tonicMidi: 69, count: 3, isSharp: true,  detail: "3 升（F♯ C♯ G♯）", isBeginner: false),
        KeySignatureDef(name: "E 大調 / C♯m", tonicMidi: 64, count: 4, isSharp: true,  detail: "4 升（F♯ C♯ G♯ D♯）", isBeginner: false),
        KeySignatureDef(name: "E♭ 大調 / Cm", tonicMidi: 63, count: 3, isSharp: false, detail: "3 降（B♭ E♭ A♭）", isBeginner: false),
        KeySignatureDef(name: "A♭ 大調 / Fm", tonicMidi: 68, count: 4, isSharp: false, detail: "4 降（B♭ E♭ A♭ D♭）", isBeginner: false)
    ]

    // Treble staff: bottom line E4 = 0, top line F5 = 8, ledger below C4 = -2, ledger above A5 = 10
    static let trebleStaffNotes: [StaffNoteSpec] = [
        StaffNoteSpec(name: "C4",  midi: 60, relativeStep: -2, accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "D4",  midi: 62, relativeStep: -1, accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "E4",  midi: 64, relativeStep: 0,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "F4",  midi: 65, relativeStep: 1,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "F♯4", midi: 66, relativeStep: 1,  accidental: 1,  isBeginner: false),
        StaffNoteSpec(name: "G4",  midi: 67, relativeStep: 2,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "A4",  midi: 69, relativeStep: 3,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "B♭4", midi: 70, relativeStep: 4,  accidental: -1, isBeginner: false),
        StaffNoteSpec(name: "B4",  midi: 71, relativeStep: 4,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "C5",  midi: 72, relativeStep: 5,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "C♯5", midi: 73, relativeStep: 5,  accidental: 1,  isBeginner: false),
        StaffNoteSpec(name: "D5",  midi: 74, relativeStep: 6,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "E♭5", midi: 75, relativeStep: 7,  accidental: -1, isBeginner: false),
        StaffNoteSpec(name: "E5",  midi: 76, relativeStep: 7,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "F5",  midi: 77, relativeStep: 8,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "G5",  midi: 79, relativeStep: 9,  accidental: 0,  isBeginner: false),
        StaffNoteSpec(name: "A5",  midi: 81, relativeStep: 10, accidental: 0,  isBeginner: false)
    ]

    // Bass staff: bottom line G2 = 0, 4th line F3 = 6, top line A3 = 8, ledger above C4 = 10, ledger below E2 = -2
    static let bassStaffNotes: [StaffNoteSpec] = [
        StaffNoteSpec(name: "E2",  midi: 40, relativeStep: -2, accidental: 0,  isBeginner: false),
        StaffNoteSpec(name: "F2",  midi: 41, relativeStep: -1, accidental: 0,  isBeginner: false),
        StaffNoteSpec(name: "G2",  midi: 43, relativeStep: 0,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "A2",  midi: 45, relativeStep: 1,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "B♭2", midi: 46, relativeStep: 2,  accidental: -1, isBeginner: false),
        StaffNoteSpec(name: "B2",  midi: 47, relativeStep: 2,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "C3",  midi: 48, relativeStep: 3,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "D3",  midi: 50, relativeStep: 4,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "E♭3", midi: 51, relativeStep: 5,  accidental: -1, isBeginner: false),
        StaffNoteSpec(name: "E3",  midi: 52, relativeStep: 5,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "F3",  midi: 53, relativeStep: 6,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "F♯3", midi: 54, relativeStep: 6,  accidental: 1,  isBeginner: false),
        StaffNoteSpec(name: "G3",  midi: 55, relativeStep: 7,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "A3",  midi: 57, relativeStep: 8,  accidental: 0,  isBeginner: true),
        StaffNoteSpec(name: "B3",  midi: 59, relativeStep: 9,  accidental: 0,  isBeginner: false),
        StaffNoteSpec(name: "C4",  midi: 60, relativeStep: 10, accidental: 0,  isBeginner: true)
    ]

    static let melodyPatterns: [MelodyPatternDef] = [
        MelodyPatternDef(degrees: [1, 2, 3], label: "1 - 2 - 3", solfege: "Do - Re - Mi",  isBeginner: true),
        MelodyPatternDef(degrees: [1, 3, 5], label: "1 - 3 - 5", solfege: "Do - Mi - Sol", isBeginner: true),
        MelodyPatternDef(degrees: [3, 2, 1], label: "3 - 2 - 1", solfege: "Mi - Re - Do",  isBeginner: true),
        MelodyPatternDef(degrees: [5, 4, 3], label: "5 - 4 - 3", solfege: "Sol - Fa - Mi", isBeginner: true),
        MelodyPatternDef(degrees: [5, 3, 1], label: "5 - 3 - 1", solfege: "Sol - Mi - Do", isBeginner: true),
        MelodyPatternDef(degrees: [1, 4, 3], label: "1 - 4 - 3", solfege: "Do - Fa - Mi",  isBeginner: true),
        MelodyPatternDef(degrees: [1, 5, 3], label: "1 - 5 - 3", solfege: "Do - Sol - Mi", isBeginner: false),
        MelodyPatternDef(degrees: [1, 6, 5], label: "1 - 6 - 5", solfege: "Do - La - Sol", isBeginner: false),
        MelodyPatternDef(degrees: [4, 5, 1], label: "4 - 5 - 1", solfege: "Fa - Sol - Do", isBeginner: false),
        MelodyPatternDef(degrees: [2, 5, 1], label: "2 - 5 - 1", solfege: "Re - Sol - Do", isBeginner: false),
        MelodyPatternDef(degrees: [1, 3, 6], label: "1 - 3 - 6", solfege: "Do - Mi - La",  isBeginner: false),
        MelodyPatternDef(degrees: [5, 6, 5], label: "5 - 6 - 5", solfege: "Sol - La - Sol", isBeginner: false)
    ]

    static func semitonesForMajorDegree(_ degree: Int) -> Int {
        switch degree {
        case 1: return 0
        case 2: return 2
        case 3: return 4
        case 4: return 5
        case 5: return 7
        case 6: return 9
        case 7: return 11
        default: return 0
        }
    }

    static func midiToFreq(_ midi: Int, centsOffset: Double = 0.0) -> Double {
        let exponent = (Double(midi - 69) + centsOffset / 100.0) / 12.0
        return 440.0 * pow(2.0, exponent)
    }

    static func freqToMidiAndCents(_ freq: Double) -> (midi: Int, cents: Double) {
        guard freq > 0 else { return (69, 0) }
        let exactMidi = 69.0 + 12.0 * log2(freq / 440.0)
        let nearest = Int(round(exactMidi))
        let cents = (exactMidi - Double(nearest)) * 100.0
        return (nearest, cents)
    }

    static func noteName(for midi: Int, useFlats: Bool = false) -> String {
        let idx = ((midi % 12) + 12) % 12
        let octave = (midi / 12) - 1
        let names = useFlats ? flatNoteNames : sharpNoteNames
        return "\(names[idx])\(octave)"
    }

    static func pitchClassName(for midi: Int, useFlats: Bool = false) -> String {
        let idx = ((midi % 12) + 12) % 12
        let names = useFlats ? flatNoteNames : sharpNoteNames
        return names[idx]
    }

    static func solfegeName(for midi: Int) -> String {
        let idx = ((midi % 12) + 12) % 12
        return solfegeChromatic[idx]
    }
}
