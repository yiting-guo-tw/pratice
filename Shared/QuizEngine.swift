import Foundation

enum QuizEngine {
    static func encodeEvents(_ events: [AudioNoteEvent]) -> String {
        let encoder = JSONEncoder()
        guard let data = try? encoder.encode(events),
              let json = String(data: data, encoding: .utf8) else {
            return "[]"
        }
        return json
    }

    static func decodeEvents(_ payload: String) -> [AudioNoteEvent] {
        guard let data = payload.data(using: .utf8),
              let events = try? JSONDecoder().decode([AudioNoteEvent].self, from: data) else {
            return []
        }
        return events
    }

    static func generateQuestion(
        mode: ExerciseMode,
        intonationDifficulty: IntonationDifficulty,
        intervalStyle: IntervalPlayStyle,
        chordStyle: ChordPlayStyle
    ) -> QuizQuestion {
        switch mode {
        case .intonation:
            return makeIntonationQuestion(difficulty: intonationDifficulty)
        case .interval:
            return makeIntervalQuestion(style: intervalStyle)
        case .chord:
            return makeChordQuestion(style: chordStyle)
        case .staff:
            return makeStaffQuestion()
        case .degree:
            return makeDegreeQuestion()
        case .scale:
            return makeScaleQuestion()
        case .progression:
            return makeProgressionQuestion()
        case .keyboard:
            return makeKeyboardQuestion()
        }
    }

    // MARK: - 1. Intonation (Cents)
    private static func makeIntonationQuestion(difficulty: IntonationDifficulty) -> QuizQuestion {
        let refMidi = Int.random(in: 60...72)
        let refFreq = MusicTheory.midiToFreq(refMidi)
        let refName = MusicTheory.noteName(for: refMidi)
        let choice = Int.random(in: 0...2) // 0 = flat, 1 = in-tune, 2 = sharp

        let centsOffset: Double
        let resultDesc: String
        switch choice {
        case 0:
            centsOffset = -Double(difficulty.rawValue)
            resultDesc = String(format: "實際偏差：-%.0f cents（偏低）", Double(difficulty.rawValue))
        case 2:
            centsOffset = Double(difficulty.rawValue)
            resultDesc = String(format: "實際偏差：+%.0f cents（偏高）", Double(difficulty.rawValue))
        default:
            centsOffset = 0.0
            resultDesc = "實際偏差：0 cents（完全準確）"
        }

        let testFreq = MusicTheory.midiToFreq(refMidi, centsOffset: centsOffset)
        let events = [
            AudioNoteEvent(f: [refFreq], s: 0.0, d: 0.65),
            AudioNoteEvent(f: [testFreq], s: 0.80, d: 0.80)
        ]
        let refOnly = [
            AudioNoteEvent(f: [refFreq], s: 0.0, d: 0.70)
        ]

        return QuizQuestion(
            id: UUID().uuidString,
            mode: .intonation,
            promptTitle: "音準微調判斷",
            promptSubtitle: "先聽基準音，再判斷第二個音",
            visual: .intonation(refNote: refName, refHz: refFreq, centsHint: difficulty.rawValue),
            options: ["♭ 偏低", "✓ 準", "♯ 偏高"],
            correctIndex: choice,
            explanation: "\(refName)（\(String(format: "%.1f", refFreq)) Hz）→ \(resultDesc)",
            audioPayload: encodeEvents(events),
            referenceAudioPayload: encodeEvents(refOnly),
            referenceButtonLabel: "基準音"
        )
    }

    // MARK: - 2. Interval
    private static func makeIntervalQuestion(style: IntervalPlayStyle) -> QuizQuestion {
        let rootMidi = Int.random(in: 60...67)
        let target = MusicTheory.intervals.randomElement()!
        let topMidi = rootMidi + target.semitones

        let distractors = MusicTheory.intervals
            .filter { $0.semitones != target.semitones }
            .shuffled()
            .prefix(3)
        let allChoices = ([target] + distractors).shuffled()
        let correctIdx = allChoices.firstIndex(of: target) ?? 0

        let f1 = MusicTheory.midiToFreq(rootMidi)
        let f2 = MusicTheory.midiToFreq(topMidi)
        let events: [AudioNoteEvent]
        let altEvents: [AudioNoteEvent]
        let altLabel: String

        if style == .ascending {
            events = [
                AudioNoteEvent(f: [f1], s: 0.0, d: 0.55),
                AudioNoteEvent(f: [f2], s: 0.60, d: 0.75)
            ]
            altEvents = [AudioNoteEvent(f: [f1, f2], s: 0.0, d: 1.0)]
            altLabel = "和聲聽"
        } else {
            events = [AudioNoteEvent(f: [f1, f2], s: 0.0, d: 1.05)]
            altEvents = [
                AudioNoteEvent(f: [f1], s: 0.0, d: 0.50),
                AudioNoteEvent(f: [f2], s: 0.55, d: 0.65)
            ]
            altLabel = "分解聽"
        }

        let rootName = MusicTheory.noteName(for: rootMidi)
        let topName = MusicTheory.noteName(for: topMidi)

        return QuizQuestion(
            id: UUID().uuidString,
            mode: .interval,
            promptTitle: "音程聽辨",
            promptSubtitle: style == .ascending ? "聆聽兩個上行音的距離" : "聆聽同時發聲的雙音程",
            visual: .label(title: "根音 \(rootName)", subtitle: "共 12 種常見音程"),
            options: allChoices.map { $0.name },
            correctIndex: correctIdx,
            explanation: "\(rootName) → \(topName) ＝ \(target.name)（\(target.semitones) 半音）",
            audioPayload: encodeEvents(events),
            referenceAudioPayload: encodeEvents(altEvents),
            referenceButtonLabel: altLabel
        )
    }

    // MARK: - 3. Chord Quality
    private static func makeChordQuestion(style: ChordPlayStyle) -> QuizQuestion {
        let rootMidi = Int.random(in: 57...65)
        let target = MusicTheory.chords.randomElement()!
        let distractors = MusicTheory.chords
            .filter { $0.name != target.name }
            .shuffled()
            .prefix(3)
        let allChoices = ([target] + distractors).shuffled()
        let correctIdx = allChoices.firstIndex(of: target) ?? 0

        let freqs = target.intervals.map { MusicTheory.midiToFreq(rootMidi + $0) }
        let blockEvents = [AudioNoteEvent(f: freqs, s: 0.0, d: 1.15)]
        let arpEvents = freqs.enumerated().map { idx, hz in
            AudioNoteEvent(f: [hz], s: Double(idx) * 0.22, d: 0.75)
        }

        let events = (style == .block) ? blockEvents : arpEvents
        let altEvents = (style == .block) ? arpEvents : blockEvents
        let altLabel = (style == .block) ? "琶音聽" : "柱式聽"
        let rootName = MusicTheory.pitchClassName(for: rootMidi)

        return QuizQuestion(
            id: UUID().uuidString,
            mode: .chord,
            promptTitle: "和弦性質聽辨",
            promptSubtitle: style == .block ? "判斷柱式和弦的色彩" : "判斷分解琶音的和弦性質",
            visual: .label(title: "根音 \(rootName)", subtitle: "\(target.intervals.count) 音和弦"),
            options: allChoices.map { $0.name },
            correctIndex: correctIdx,
            explanation: "\(rootName)\(target.shortSymbol)（\(target.formula)）",
            audioPayload: encodeEvents(events),
            referenceAudioPayload: encodeEvents(altEvents),
            referenceButtonLabel: altLabel
        )
    }

    // MARK: - 4. Staff & Key Signature
    private static func makeStaffQuestion() -> QuizQuestion {
        let isKeySig = Bool.random()
        if isKeySig {
            let target = MusicTheory.keySignatures.randomElement()!
            let distractors = MusicTheory.keySignatures
                .filter { $0.name != target.name }
                .shuffled()
                .prefix(3)
            let allChoices = ([target] + distractors).shuffled()
            let correctIdx = allChoices.firstIndex(of: target) ?? 0

            // Play the major scale of that key
            let majorIntervals = [0, 2, 4, 5, 7, 9, 11, 12]
            let events = majorIntervals.enumerated().map { idx, semi in
                AudioNoteEvent(f: [MusicTheory.midiToFreq(target.tonicMidi + semi)], s: Double(idx) * 0.17, d: 0.30)
            }

            return QuizQuestion(
                id: UUID().uuidString,
                mode: .staff,
                promptTitle: "調號辨識",
                promptSubtitle: "根據五線譜上的升降記號判斷調性",
                visual: .keySignature(count: target.count, isSharp: target.isSharp),
                options: allChoices.map { $0.name },
                correctIndex: correctIdx,
                explanation: "\(target.name)：\(target.detail)",
                audioPayload: encodeEvents(events),
                referenceAudioPayload: nil,
                referenceButtonLabel: nil
            )
        } else {
            let target = MusicTheory.trebleStaffNotes.randomElement()!
            let distractors = MusicTheory.trebleStaffNotes
                .filter { $0.name != target.name }
                .shuffled()
                .prefix(3)
            let allChoices = ([target] + distractors).shuffled()
            let correctIdx = allChoices.firstIndex(of: target) ?? 0

            let freq = MusicTheory.midiToFreq(target.midi)
            let events = [AudioNoteEvent(f: [freq], s: 0.0, d: 0.85)]

            return QuizQuestion(
                id: UUID().uuidString,
                mode: .staff,
                promptTitle: "高音譜號識譜",
                promptSubtitle: "辨識譜上音符，可點播放聽音高",
                visual: .staffNote(step: target.diatonicStep, accidental: target.accidental),
                options: allChoices.map { $0.name },
                correctIndex: correctIdx,
                explanation: "此音為 \(target.name)（\(String(format: "%.1f", freq)) Hz）",
                audioPayload: encodeEvents(events),
                referenceAudioPayload: nil,
                referenceButtonLabel: nil
            )
        }
    }

    // MARK: - 5. Scale Degree (Functional Ear Training)
    private static func makeDegreeQuestion() -> QuizQuestion {
        let keyMidi = Int.random(in: 60...67)
        let keyName = MusicTheory.pitchClassName(for: keyMidi)
        let target = MusicTheory.majorDegrees.randomElement()!

        let distractors = MusicTheory.majorDegrees
            .filter { $0.index != target.index }
            .shuffled()
            .prefix(3)
        let allChoices = ([target] + distractors).shuffled()
        let correctIdx = allChoices.firstIndex(where: { $0.index == target.index }) ?? 0

        // Short I - IV - V - I cadence + target note
        let chordI  = [0, 4, 7].map { MusicTheory.midiToFreq(keyMidi + $0) }
        let chordIV = [5, 9, 12].map { MusicTheory.midiToFreq(keyMidi + $0) }
        let chordV  = [7, 11, 14].map { MusicTheory.midiToFreq(keyMidi + $0) }
        let targetFreq = MusicTheory.midiToFreq(keyMidi + target.semitones)

        let events = [
            AudioNoteEvent(f: chordI,  s: 0.00, d: 0.30),
            AudioNoteEvent(f: chordIV, s: 0.32, d: 0.30),
            AudioNoteEvent(f: chordV,  s: 0.64, d: 0.30),
            AudioNoteEvent(f: chordI,  s: 0.96, d: 0.38),
            AudioNoteEvent(f: [targetFreq], s: 1.50, d: 0.85)
        ]
        let tonicOnly = [AudioNoteEvent(f: chordI, s: 0.0, d: 0.70)]

        return QuizQuestion(
            id: UUID().uuidString,
            mode: .degree,
            promptTitle: "功能級數（相對音高）",
            promptSubtitle: "先播 I-IV-V-I 定調，再聽最後的單音",
            visual: .label(title: "\(keyName) 大調定調", subtitle: "辨識最後一音的唱名級數"),
            options: allChoices.map { $0.label },
            correctIndex: correctIdx,
            explanation: "\(keyName) 大調第 \(target.index) 級：\(target.solfege)（\(MusicTheory.noteName(for: keyMidi + target.semitones))）",
            audioPayload: encodeEvents(events),
            referenceAudioPayload: encodeEvents(tonicOnly),
            referenceButtonLabel: "主和弦"
        )
    }

    // MARK: - 6. Scale / Mode
    private static func makeScaleQuestion() -> QuizQuestion {
        let rootMidi = Int.random(in: 60...65)
        let rootName = MusicTheory.pitchClassName(for: rootMidi)
        let target = MusicTheory.scales.randomElement()!
        let distractors = MusicTheory.scales
            .filter { $0.name != target.name }
            .shuffled()
            .prefix(3)
        let allChoices = ([target] + distractors).shuffled()
        let correctIdx = allChoices.firstIndex(of: target) ?? 0

        let events = target.intervals.enumerated().map { idx, semi in
            let isLast = (idx == target.intervals.count - 1)
            return AudioNoteEvent(
                f: [MusicTheory.midiToFreq(rootMidi + semi)],
                s: Double(idx) * 0.21,
                d: isLast ? 0.60 : 0.28
            )
        }

        return QuizQuestion(
            id: UUID().uuidString,
            mode: .scale,
            promptTitle: "音階與調式聽辨",
            promptSubtitle: "聆聽上行音階判斷調式",
            visual: .label(title: "\(rootName) 起音音階", subtitle: "8 個上行音"),
            options: allChoices.map { $0.name },
            correctIndex: correctIdx,
            explanation: "\(rootName) \(target.name)：\(target.description)",
            audioPayload: encodeEvents(events),
            referenceAudioPayload: nil,
            referenceButtonLabel: nil
        )
    }

    // MARK: - 7. Chord Progression
    private static func makeProgressionQuestion() -> QuizQuestion {
        let keyMidi = Int.random(in: 60...65)
        let keyName = MusicTheory.pitchClassName(for: keyMidi)
        let target = MusicTheory.progressions.randomElement()!
        let distractors = MusicTheory.progressions
            .filter { $0.roman != target.roman }
            .shuffled()
            .prefix(3)
        let allChoices = ([target] + distractors).shuffled()
        let correctIdx = allChoices.firstIndex(of: target) ?? 0

        let events = target.chords.enumerated().map { idx, ch in
            let freqs = ch.quality.map { MusicTheory.midiToFreq(keyMidi + ch.degreeOffset + $0) }
            return AudioNoteEvent(f: freqs, s: Double(idx) * 0.52, d: 0.48)
        }
        let chordSymbols = target.chords.map { ch in
            "\(MusicTheory.pitchClassName(for: keyMidi + ch.degreeOffset))\(ch.suffix)"
        }.joined(separator: " - ")

        return QuizQuestion(
            id: UUID().uuidString,
            mode: .progression,
            promptTitle: "和弦進行聽辨",
            promptSubtitle: "聆聽 4 個和弦進行（\(keyName) 大調）",
            visual: .label(title: "\(keyName) 大調進行", subtitle: "4 小節常見進行"),
            options: allChoices.map { $0.roman },
            correctIndex: correctIdx,
            explanation: "\(target.roman)（\(chordSymbols)）",
            audioPayload: encodeEvents(events),
            referenceAudioPayload: nil,
            referenceButtonLabel: nil
        )
    }

    // MARK: - 8. Piano Keyboard Identification
    private static func makeKeyboardQuestion() -> QuizQuestion {
        let isChordMode = Bool.random()
        if isChordMode {
            let candidates: [(name: String, midis: [Int], formula: String)] = [
                ("C 大三",  [60, 64, 67], "C - E - G"),
                ("Cm 小三", [60, 63, 67], "C - E♭ - G"),
                ("Dm 小三", [62, 65, 69], "D - F - A"),
                ("D 大三",  [62, 66, 69], "D - F♯ - A"),
                ("Em 小三", [64, 67, 71], "E - G - B"),
                ("F 大三",  [65, 69, 72], "F - A - C"),
                ("G 大三",  [67, 71, 74], "G - B - D"),
                ("Am 小三", [69, 72, 76], "A - C - E")
            ]
            let target = candidates.randomElement()!
            let distractors = candidates.filter { $0.name != target.name }.shuffled().prefix(3)
            let allChoices = ([target] + distractors).shuffled()
            let correctIdx = allChoices.firstIndex(where: { $0.name == target.name }) ?? 0

            let freqs = target.midis.map { MusicTheory.midiToFreq($0) }
            let events = [AudioNoteEvent(f: freqs, s: 0.0, d: 1.0)]

            return QuizQuestion(
                id: UUID().uuidString,
                mode: .keyboard,
                promptTitle: "鍵盤和弦辨識",
                promptSubtitle: "辨識高亮琴鍵組成的和弦",
                visual: .keyboard(midis: target.midis),
                options: allChoices.map { $0.name },
                correctIndex: correctIdx,
                explanation: "\(target.name)（\(target.formula)）",
                audioPayload: encodeEvents(events),
                referenceAudioPayload: nil,
                referenceButtonLabel: nil
            )
        } else {
            let midi = Int.random(in: 60...75) // C4..D#5
            let targetName = MusicTheory.noteName(for: midi)
            var distractorSet = Set<String>()
            while distractorSet.count < 3 {
                let candidate = MusicTheory.noteName(for: Int.random(in: 60...75))
                if candidate != targetName {
                    distractorSet.insert(candidate)
                }
            }
            let allChoices = ([targetName] + Array(distractorSet)).shuffled()
            let correctIdx = allChoices.firstIndex(of: targetName) ?? 0
            let freq = MusicTheory.midiToFreq(midi)
            let events = [AudioNoteEvent(f: [freq], s: 0.0, d: 0.80)]

            return QuizQuestion(
                id: UUID().uuidString,
                mode: .keyboard,
                promptTitle: "鍵盤音名辨識",
                promptSubtitle: "辨識高亮琴鍵，可點播放試聽",
                visual: .keyboard(midis: [midi]),
                options: allChoices,
                correctIndex: correctIdx,
                explanation: "高亮琴鍵為 \(targetName)（\(String(format: "%.1f", freq)) Hz）",
                audioPayload: encodeEvents(events),
                referenceAudioPayload: nil,
                referenceButtonLabel: nil
            )
        }
    }
}
