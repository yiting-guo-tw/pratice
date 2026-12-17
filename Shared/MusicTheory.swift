import Foundation

struct IntervalDef: Hashable {
    let semitones: Int
    let name: String
    let shortName: String
}

struct ChordDef: Hashable {
    let name: String
    let shortSymbol: String
    let intervals: [Int]
    let formula: String
}

struct ScaleDef: Hashable {
    let name: String
    let intervals: [Int]
    let description: String
}

struct ProgressionDef: Hashable {
    let name: String
    let roman: String
    let chords: [(degreeOffset: Int, quality: [Int], suffix: String)]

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
}

struct StaffNoteSpec: Hashable {
    let name: String
    let midi: Int
    let diatonicStep: Int // C4 = 0, D4 = 1, E4 = 2, ..., A5 = 12
    let accidental: Int   // -1 = flat, 0 = natural, +1 = sharp
}

enum MusicTheory {
    static let sharpNoteNames = ["C", "C♯", "D", "D♯", "E", "F", "F♯", "G", "G♯", "A", "A♯", "B"]
    static let flatNoteNames  = ["C", "D♭", "D", "E♭", "E", "F", "G♭", "G", "A♭", "A", "B♭", "B"]

    static let majorDegrees: [(index: Int, semitones: Int, solfege: String, label: String)] = [
        (1, 0,  "Do",  "1 (Do)"),
        (2, 2,  "Re",  "2 (Re)"),
        (3, 4,  "Mi",  "3 (Mi)"),
        (4, 5,  "Fa",  "4 (Fa)"),
        (5, 7,  "Sol", "5 (Sol)"),
        (6, 9,  "La",  "6 (La)"),
        (7, 11, "Ti",  "7 (Ti)")
    ]

    static let intervals: [IntervalDef] = [
        IntervalDef(semitones: 1,  name: "小二度", shortName: "m2"),
        IntervalDef(semitones: 2,  name: "大二度", shortName: "M2"),
        IntervalDef(semitones: 3,  name: "小三度", shortName: "m3"),
        IntervalDef(semitones: 4,  name: "大三度", shortName: "M3"),
        IntervalDef(semitones: 5,  name: "純四度", shortName: "P4"),
        IntervalDef(semitones: 6,  name: "增四／減五", shortName: "TT"),
        IntervalDef(semitones: 7,  name: "純五度", shortName: "P5"),
        IntervalDef(semitones: 8,  name: "小六度", shortName: "m6"),
        IntervalDef(semitones: 9,  name: "大六度", shortName: "M6"),
        IntervalDef(semitones: 10, name: "小七度", shortName: "m7"),
        IntervalDef(semitones: 11, name: "大七度", shortName: "M7"),
        IntervalDef(semitones: 12, name: "純八度", shortName: "P8")
    ]

    static let chords: [ChordDef] = [
        ChordDef(name: "大三和弦", shortSymbol: "Maj",   intervals: [0, 4, 7],     formula: "1 - 3 - 5"),
        ChordDef(name: "小三和弦", shortSymbol: "m",     intervals: [0, 3, 7],     formula: "1 - ♭3 - 5"),
        ChordDef(name: "增三和弦", shortSymbol: "aug",   intervals: [0, 4, 8],     formula: "1 - 3 - ♯5"),
        ChordDef(name: "減三和弦", shortSymbol: "dim",   intervals: [0, 3, 6],     formula: "1 - ♭3 - ♭5"),
        ChordDef(name: "大七和弦", shortSymbol: "Maj7",  intervals: [0, 4, 7, 11], formula: "1 - 3 - 5 - 7"),
        ChordDef(name: "屬七和弦", shortSymbol: "7",     intervals: [0, 4, 7, 10], formula: "1 - 3 - 5 - ♭7"),
        ChordDef(name: "小七和弦", shortSymbol: "m7",    intervals: [0, 3, 7, 10], formula: "1 - ♭3 - 5 - ♭7"),
        ChordDef(name: "半減七",   shortSymbol: "m7♭5",  intervals: [0, 3, 6, 10], formula: "1 - ♭3 - ♭5 - ♭7"),
        ChordDef(name: "減七和弦", shortSymbol: "dim7",  intervals: [0, 3, 6, 9],  formula: "1 - ♭3 - ♭5 - 𝄫7")
    ]

    static let scales: [ScaleDef] = [
        ScaleDef(name: "自然大調", intervals: [0, 2, 4, 5, 7, 9, 11, 12], description: "全-全-半-全-全-全-半"),
        ScaleDef(name: "自然小調", intervals: [0, 2, 3, 5, 7, 8, 10, 12], description: "全-半-全-全-半-全-全"),
        ScaleDef(name: "和聲小調", intervals: [0, 2, 3, 5, 7, 8, 11, 12], description: "自然小調升第七音"),
        ScaleDef(name: "旋律小調", intervals: [0, 2, 3, 5, 7, 9, 11, 12], description: "自然小調升六、七音"),
        ScaleDef(name: "Dorian",   intervals: [0, 2, 3, 5, 7, 9, 10, 12], description: "自然小調升第六音"),
        ScaleDef(name: "Phrygian", intervals: [0, 1, 3, 5, 7, 8, 10, 12], description: "自然小調降第二音"),
        ScaleDef(name: "Lydian",   intervals: [0, 2, 4, 6, 7, 9, 11, 12], description: "自然大調升第四音"),
        ScaleDef(name: "Mixolydian", intervals: [0, 2, 4, 5, 7, 9, 10, 12], description: "自然大調降第七音")
    ]

    static let progressions: [ProgressionDef] = [
        ProgressionDef(
            name: "I - V - vi - IV",
            roman: "I - V - vi - IV",
            chords: [(0, [0,4,7], ""), (7, [0,4,7], ""), (9, [0,3,7], "m"), (5, [0,4,7], "")]
        ),
        ProgressionDef(
            name: "ii - V - I - vi",
            roman: "ii - V - I - vi",
            chords: [(2, [0,3,7], "m"), (7, [0,4,7], ""), (0, [0,4,7], ""), (9, [0,3,7], "m")]
        ),
        ProgressionDef(
            name: "I - vi - IV - V",
            roman: "I - vi - IV - V",
            chords: [(0, [0,4,7], ""), (9, [0,3,7], "m"), (5, [0,4,7], ""), (7, [0,4,7], "")]
        ),
        ProgressionDef(
            name: "I - IV - V - I",
            roman: "I - IV - V - I",
            chords: [(0, [0,4,7], ""), (5, [0,4,7], ""), (7, [0,4,7], ""), (0, [0,4,7], "")]
        ),
        ProgressionDef(
            name: "vi - IV - I - V",
            roman: "vi - IV - I - V",
            chords: [(9, [0,3,7], "m"), (5, [0,4,7], ""), (0, [0,4,7], ""), (7, [0,4,7], "")]
        ),
        ProgressionDef(
            name: "I - IV - vi - V",
            roman: "I - IV - vi - V",
            chords: [(0, [0,4,7], ""), (5, [0,4,7], ""), (9, [0,3,7], "m"), (7, [0,4,7], "")]
        )
    ]

    static let keySignatures: [KeySignatureDef] = [
        KeySignatureDef(name: "C 大調 / Am",  tonicMidi: 60, count: 0, isSharp: true,  detail: "無升降記號"),
        KeySignatureDef(name: "G 大調 / Em",  tonicMidi: 67, count: 1, isSharp: true,  detail: "1 升（F♯）"),
        KeySignatureDef(name: "D 大調 / Bm",  tonicMidi: 62, count: 2, isSharp: true,  detail: "2 升（F♯ C♯）"),
        KeySignatureDef(name: "A 大調 / F♯m", tonicMidi: 69, count: 3, isSharp: true,  detail: "3 升（F♯ C♯ G♯）"),
        KeySignatureDef(name: "E 大調 / C♯m", tonicMidi: 64, count: 4, isSharp: true,  detail: "4 升（F♯ C♯ G♯ D♯）"),
        KeySignatureDef(name: "F 大調 / Dm",  tonicMidi: 65, count: 1, isSharp: false, detail: "1 降（B♭）"),
        KeySignatureDef(name: "B♭ 大調 / Gm", tonicMidi: 70, count: 2, isSharp: false, detail: "2 降（B♭ E♭）"),
        KeySignatureDef(name: "E♭ 大調 / Cm", tonicMidi: 63, count: 3, isSharp: false, detail: "3 降（B♭ E♭ A♭）"),
        KeySignatureDef(name: "A♭ 大調 / Fm", tonicMidi: 68, count: 4, isSharp: false, detail: "4 降（B♭ E♭ A♭ D♭）")
    ]

    static let trebleStaffNotes: [StaffNoteSpec] = [
        StaffNoteSpec(name: "C4",  midi: 60, diatonicStep: 0,  accidental: 0),
        StaffNoteSpec(name: "D4",  midi: 62, diatonicStep: 1,  accidental: 0),
        StaffNoteSpec(name: "E4",  midi: 64, diatonicStep: 2,  accidental: 0),
        StaffNoteSpec(name: "F4",  midi: 65, diatonicStep: 3,  accidental: 0),
        StaffNoteSpec(name: "F♯4", midi: 66, diatonicStep: 3,  accidental: 1),
        StaffNoteSpec(name: "G4",  midi: 67, diatonicStep: 4,  accidental: 0),
        StaffNoteSpec(name: "A4",  midi: 69, diatonicStep: 5,  accidental: 0),
        StaffNoteSpec(name: "B♭4", midi: 70, diatonicStep: 6,  accidental: -1),
        StaffNoteSpec(name: "B4",  midi: 71, diatonicStep: 6,  accidental: 0),
        StaffNoteSpec(name: "C5",  midi: 72, diatonicStep: 7,  accidental: 0),
        StaffNoteSpec(name: "C♯5", midi: 73, diatonicStep: 7,  accidental: 1),
        StaffNoteSpec(name: "D5",  midi: 74, diatonicStep: 8,  accidental: 0),
        StaffNoteSpec(name: "E♭5", midi: 75, diatonicStep: 9,  accidental: -1),
        StaffNoteSpec(name: "E5",  midi: 76, diatonicStep: 9,  accidental: 0),
        StaffNoteSpec(name: "F5",  midi: 77, diatonicStep: 10, accidental: 0),
        StaffNoteSpec(name: "G5",  midi: 79, diatonicStep: 11, accidental: 0),
        StaffNoteSpec(name: "A5",  midi: 81, diatonicStep: 12, accidental: 0)
    ]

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
}
