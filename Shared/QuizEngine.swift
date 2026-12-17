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

    private static func weightedPick<T>(
        from items: [T],
        key: (T) -> String,
        weights: [String: Int]
    ) -> T {
        let scored = items.map { item -> (item: T, w: Int) in
            let extra = min(6, max(0, weights[key(item), default: 0]))
            return (item, 1 + extra)
        }
        let total = scored.reduce(0) { $0 + $1.w }
        guard total > 0 else { return items[0] }
        var r = Int.random(in: 0..<total)
        for pair in scored {
            r -= pair.w
            if r < 0 { return pair.item }
        }
        return items[0]
    }

    static func generateQuestion(
        mode: ExerciseMode,
        intonationPreset: IntonationPreset,
        intervalStyle: IntervalPlayStyle,
        chordStyle: ChordPlayStyle,
        staffClefMode: StaffClefMode,
        beginnerOnly: Bool,
        wrongWeights: [String: Int]
    ) -> QuizQuestion {
        switch mode {
        case .intonation:
            return makeIntonationQuestion(preset: intonationPreset)
        case .interval:
            return makeIntervalQuestion(style: intervalStyle, beginnerOnly: beginnerOnly, wrongWeights: wrongWeights)
        case .chord:
            return makeChordQuestion(style: chordStyle, beginnerOnly: beginnerOnly, wrongWeights: wrongWeights)
        case .staff:
            return makeStaffQuestion(clefMode: staffClefMode, beginnerOnly: beginnerOnly, wrongWeights: wrongWeights)
        case .degree:
            return makeDegreeQuestion(beginnerOnly: beginnerOnly, wrongWeights: wrongWeights)
        case .melody:
            return makeMelodyQuestion(beginnerOnly: beginnerOnly, wrongWeights: wrongWeights)
        case .inversion:
            return makeInversionQuestion(style: chordStyle, wrongWeights: wrongWeights)
        case .progression:
            return makeProgressionQuestion(beginnerOnly: beginnerOnly, wrongWeights: wrongWeights)
        case .scale:
            return makeScaleQuestion(beginnerOnly: beginnerOnly, wrongWeights: wrongWeights)
        case .keyboard:
            return makeKeyboardQuestion(beginnerOnly: beginnerOnly)
        }
    }

    // MARK: - 1. Intonation (Single-note & Harmonic Perfect 5th)
    private static func makeIntonationQuestion(preset: IntonationPreset) -> QuizQuestion {
        let refMidi = Int.random(in: 60...69)
        let refFreq = MusicTheory.midiToFreq(refMidi)
        let refName = MusicTheory.noteName(for: refMidi)
        let choice = Int.random(in: 0...2) // 0 = flat, 1 = in-tune, 2 = sharp
        let cents = Double(preset.cents)

        let centsOffset: Double
        let resultDesc: String
        switch choice {
        case 0:
            centsOffset = -cents
            resultDesc = String(format: "實際偏差：-%.0f cents（偏低）", cents)
        case 2:
            centsOffset = cents
            resultDesc = String(format: "實際偏差：+%.0f cents（偏高）", cents)
        default:
            centsOffset = 0.0
            resultDesc = "實際偏差：0 cents（完全準確）"
        }

        if preset.isHarmonicFifth {
            let fifthMidi = refMidi + 7
            let fifthName = MusicTheory.noteName(for: fifthMidi)
            let testFifthFreq = MusicTheory.midiToFreq(fifthMidi, centsOffset: centsOffset)
            let pureFifthFreq = MusicTheory.midiToFreq(fifthMidi, centsOffset: 0.0)

            let events = [
                AudioNoteEvent(f: [refFreq], s: 0.0, d: 0.45),
                AudioNoteEvent(f: [refFreq, testFifthFreq], s: 0.50, d: 1.15)
            ]
            let pureRef = [
                AudioNoteEvent(f: [refFreq, pureFifthFreq], s: 0.0, d: 0.90)
            ]

            return QuizQuestion(
                id: UUID().uuidString,
                mode: .intonation,
                topicKey: "intonation:\(preset.rawValue)",
                promptTitle: "雙音五度音準判斷",
                promptSubtitle: "聽純五度高音（\(fifthName)）有無偏高或偏低",
                beginnerTip: "1 個半音 = 100 cents（音分）。準確的純五度聽起來非常平穩融合；若有偏差會出現微微晃動的「拍音」感。",
                visual: .intonation(refNote: "\(refName)+\(fifthName)", refHz: refFreq, centsHint: preset.cents, subtitle: "高音偏差"),
                options: ["♭ 偏低", "✓ 準", "♯ 偏高"],
                correctIndex: choice,
                explanation: "\(refName)→\(fifthName) 純五度：\(resultDesc)",
                audioPayload: encodeEvents(events),
                referenceAudioPayload: encodeEvents(pureRef),
                referenceButtonLabel: "標準五度"
            )
        } else {
            let testFreq = MusicTheory.midiToFreq(refMidi, centsOffset: centsOffset)
            let events = [
                AudioNoteEvent(f: [refFreq], s: 0.0, d: 0.60),
                AudioNoteEvent(f: [testFreq], s: 0.75, d: 0.80)
            ]
            let refOnly = [AudioNoteEvent(f: [refFreq], s: 0.0, d: 0.65)]

            return QuizQuestion(
                id: UUID().uuidString,
                mode: .intonation,
                topicKey: "intonation:\(preset.rawValue)",
                promptTitle: "音準微調判斷",
                promptSubtitle: "先聽基準音，再判斷第二個音",
                beginnerTip: "1 個半音 = 100 cents（¢）。±\(preset.cents)¢ 代表微調誤差；覺得第二音較亮、往上飄是「♯ 偏高」，較暗、往下沉是「♭ 偏低」。",
                visual: .intonation(refNote: refName, refHz: refFreq, centsHint: preset.cents),
                options: ["♭ 偏低", "✓ 準", "♯ 偏高"],
                correctIndex: choice,
                explanation: "\(refName)（\(String(format: "%.1f", refFreq)) Hz）→ \(resultDesc)",
                audioPayload: encodeEvents(events),
                referenceAudioPayload: encodeEvents(refOnly),
                referenceButtonLabel: "基準音"
            )
        }
    }

    // MARK: - 2. Interval (Ascending, Descending, Harmonic)
    private static func makeIntervalQuestion(
        style: IntervalPlayStyle,
        beginnerOnly: Bool,
        wrongWeights: [String: Int]
    ) -> QuizQuestion {
        let pool = beginnerOnly ? MusicTheory.intervals.filter { $0.isBeginner } : MusicTheory.intervals
        let target = weightedPick(from: pool, key: { "interval:\($0.semitones)" }, weights: wrongWeights)
        let distractors = pool.filter { $0.semitones != target.semitones }.shuffled().prefix(3)
        let allChoices = ([target] + distractors).shuffled()
        let correctIdx = allChoices.firstIndex(of: target) ?? 0

        let rootMidi = Int.random(in: 60...67)
        let topMidi = rootMidi + target.semitones
        let fLow = MusicTheory.midiToFreq(rootMidi)
        let fHigh = MusicTheory.midiToFreq(topMidi)

        let events: [AudioNoteEvent]
        let altEvents: [AudioNoteEvent]
        let altLabel: String
        let subtitle: String
        let arrowText: String

        switch style {
        case .ascending:
            events = [
                AudioNoteEvent(f: [fLow], s: 0.0, d: 0.55),
                AudioNoteEvent(f: [fHigh], s: 0.60, d: 0.75)
            ]
            altEvents = [AudioNoteEvent(f: [fLow, fHigh], s: 0.0, d: 1.0)]
            altLabel = "和聲聽"
            subtitle = "聆聽由低到高的兩個音距離"
            arrowText = "\(MusicTheory.noteName(for: rootMidi)) ↗ \(MusicTheory.noteName(for: topMidi))"
        case .descending:
            events = [
                AudioNoteEvent(f: [fHigh], s: 0.0, d: 0.55),
                AudioNoteEvent(f: [fLow], s: 0.60, d: 0.75)
            ]
            altEvents = [
                AudioNoteEvent(f: [fLow], s: 0.0, d: 0.50),
                AudioNoteEvent(f: [fHigh], s: 0.55, d: 0.65)
            ]
            altLabel = "上行聽"
            subtitle = "聆聽由高到低的兩個音距離（下行）"
            arrowText = "\(MusicTheory.noteName(for: topMidi)) ↘ \(MusicTheory.noteName(for: rootMidi))"
        case .harmonic:
            events = [AudioNoteEvent(f: [fLow, fHigh], s: 0.0, d: 1.05)]
            altEvents = [
                AudioNoteEvent(f: [fLow], s: 0.0, d: 0.50),
                AudioNoteEvent(f: [fHigh], s: 0.55, d: 0.65)
            ]
            altLabel = "分解聽"
            subtitle = "聆聽同時發聲的雙音程"
            arrowText = "\(MusicTheory.noteName(for: rootMidi)) + \(MusicTheory.noteName(for: topMidi))"
        }

        let startNoteName = (style == .descending)
            ? MusicTheory.noteName(for: topMidi)
            : MusicTheory.noteName(for: rootMidi)

        return QuizQuestion(
            id: UUID().uuidString,
            mode: .interval,
            topicKey: "interval:\(target.semitones)",
            promptTitle: "音程聽辨（\(style.label)）",
            promptSubtitle: subtitle,
            beginnerTip: "音程是指兩個音之間相差的半音數。技巧：可以把兩個音在心裡哼成熟悉的歌（如《小星星》開頭是純五度、《兩隻老虎》是大三度）。",
            visual: .label(title: "起音 \(startNoteName)", subtitle: beginnerOnly ? "新手 6 種基礎音程" : "全部 12 種音程"),
            options: allChoices.map { $0.name },
            correctIndex: correctIdx,
            explanation: "\(arrowText) ＝ \(target.name)（\(target.semitones) 半音 · \(target.mnemonic)）",
            audioPayload: encodeEvents(events),
            referenceAudioPayload: encodeEvents(altEvents),
            referenceButtonLabel: altLabel
        )
    }

    // MARK: - 3. Chord Quality
    private static func makeChordQuestion(
        style: ChordPlayStyle,
        beginnerOnly: Bool,
        wrongWeights: [String: Int]
    ) -> QuizQuestion {
        let pool = beginnerOnly ? MusicTheory.chords.filter { $0.isBeginner } : MusicTheory.chords
        let target = weightedPick(from: pool, key: { "chord:\($0.name)" }, weights: wrongWeights)
        let distractors = pool.filter { $0.name != target.name }.shuffled().prefix(3)
        let allChoices = ([target] + distractors).shuffled()
        let correctIdx = allChoices.firstIndex(of: target) ?? 0

        let rootMidi = Int.random(in: 57...65)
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
            topicKey: "chord:\(target.name)",
            promptTitle: "和弦性質聽辨",
            promptSubtitle: style == .block ? "感受同時彈奏（柱式）的和弦情緒" : "聽逐音彈出（琶音）的和弦色彩",
            beginnerTip: "先聽整體情緒：大三明亮穩定、小三憂鬱柔和、減三緊張、增三漂浮；七和弦則多了一個第 7 音，聽起來更豐滿或有爵士感。",
            visual: .label(title: "根音 \(rootName)", subtitle: beginnerOnly ? "新手 4 種基礎三和弦" : "\(target.intervals.count) 音和弦"),
            options: allChoices.map { $0.name },
            correctIndex: correctIdx,
            explanation: "\(rootName)\(target.shortSymbol)（\(target.formula) · \(target.mood)）",
            audioPayload: encodeEvents(events),
            referenceAudioPayload: encodeEvents(altEvents),
            referenceButtonLabel: altLabel
        )
    }

    // MARK: - 4. Staff & Key Signatures (Treble + Bass + KeySig)
    private static func makeStaffQuestion(
        clefMode: StaffClefMode,
        beginnerOnly: Bool,
        wrongWeights: [String: Int]
    ) -> QuizQuestion {
        let chosenMode: StaffClefMode
        if clefMode == .mixed {
            chosenMode = [.treble, .bass, .keySig].randomElement()!
        } else {
            chosenMode = clefMode
        }

        switch chosenMode {
        case .keySig:
            let pool = beginnerOnly ? MusicTheory.keySignatures.filter { $0.isBeginner } : MusicTheory.keySignatures
            let target = weightedPick(from: pool, key: { "keysig:\($0.name)" }, weights: wrongWeights)
            let distractors = pool.filter { $0.name != target.name }.shuffled().prefix(3)
            let allChoices = ([target] + distractors).shuffled()
            let correctIdx = allChoices.firstIndex(of: target) ?? 0

            let majorIntervals = [0, 2, 4, 5, 7, 9, 11, 12]
            let events = majorIntervals.enumerated().map { idx, semi in
                AudioNoteEvent(f: [MusicTheory.midiToFreq(target.tonicMidi + semi)], s: Double(idx) * 0.17, d: 0.30)
            }

            return QuizQuestion(
                id: UUID().uuidString,
                mode: .staff,
                topicKey: "keysig:\(target.name)",
                promptTitle: "調號辨識",
                promptSubtitle: "根據五線譜上的升降記號判斷調性",
                beginnerTip: "口訣：看最後一個升記號往上加半音就是大調主音（例：1 升 F♯ → G 大調）；降記號則是倒數第二個降記號（1 降 B♭ 記 F 大調）。",
                visual: .keySignature(count: target.count, isSharp: target.isSharp),
                options: allChoices.map { $0.name },
                correctIndex: correctIdx,
                explanation: "\(target.name)：\(target.detail)",
                audioPayload: encodeEvents(events),
                referenceAudioPayload: nil,
                referenceButtonLabel: nil
            )

        case .bass:
            let pool = beginnerOnly ? MusicTheory.bassStaffNotes.filter { $0.isBeginner } : MusicTheory.bassStaffNotes
            let target = weightedPick(from: pool, key: { "bass:\($0.name)" }, weights: wrongWeights)
            let distractors = pool.filter { $0.name != target.name }.shuffled().prefix(3)
            let allChoices = ([target] + distractors).shuffled()
            let correctIdx = allChoices.firstIndex(of: target) ?? 0

            let freq = MusicTheory.midiToFreq(target.midi)
            let events = [AudioNoteEvent(f: [freq], s: 0.0, d: 0.85)]

            return QuizQuestion(
                id: UUID().uuidString,
                mode: .staff,
                topicKey: "bass:\(target.name)",
                promptTitle: "低音譜號識譜",
                promptSubtitle: "辨識低音譜表（𝄢）上的音符",
                beginnerTip: "低音譜號（𝄢）兩點夾住的第 4 條線就是 F3！五條線由下到上口訣：G - B - D - F - A；四個間：A - C - E - G。",
                visual: .staffNote(step: target.relativeStep, accidental: target.accidental, clef: .bass),
                options: allChoices.map { $0.name },
                correctIndex: correctIdx,
                explanation: "低音譜號此音為 \(target.name)（\(MusicTheory.solfegeName(for: target.midi)) · \(String(format: "%.1f", freq)) Hz）",
                audioPayload: encodeEvents(events),
                referenceAudioPayload: nil,
                referenceButtonLabel: nil
            )

        default:
            let pool = beginnerOnly ? MusicTheory.trebleStaffNotes.filter { $0.isBeginner } : MusicTheory.trebleStaffNotes
            let target = weightedPick(from: pool, key: { "treble:\($0.name)" }, weights: wrongWeights)
            let distractors = pool.filter { $0.name != target.name }.shuffled().prefix(3)
            let allChoices = ([target] + distractors).shuffled()
            let correctIdx = allChoices.firstIndex(of: target) ?? 0

            let freq = MusicTheory.midiToFreq(target.midi)
            let events = [AudioNoteEvent(f: [freq], s: 0.0, d: 0.85)]

            return QuizQuestion(
                id: UUID().uuidString,
                mode: .staff,
                topicKey: "treble:\(target.name)",
                promptTitle: "高音譜號識譜",
                promptSubtitle: "辨識高音譜表（𝄞）上的音符",
                beginnerTip: "高音譜號（𝄞）螺旋中心繞住第 2 線就是 G4！五條線由下到上：E - G - B - D - F；四個間正好拼成英文 FACE。",
                visual: .staffNote(step: target.relativeStep, accidental: target.accidental, clef: .treble),
                options: allChoices.map { $0.name },
                correctIndex: correctIdx,
                explanation: "高音譜號此音為 \(target.name)（\(MusicTheory.solfegeName(for: target.midi)) · \(String(format: "%.1f", freq)) Hz）",
                audioPayload: encodeEvents(events),
                referenceAudioPayload: nil,
                referenceButtonLabel: nil
            )
        }
    }

    // MARK: - 5. Scale Degree (Functional Ear Training)
    private static func makeDegreeQuestion(beginnerOnly: Bool, wrongWeights: [String: Int]) -> QuizQuestion {
        let keyMidi = Int.random(in: 60...67)
        let keyName = MusicTheory.pitchClassName(for: keyMidi)
        let pool = beginnerOnly ? MusicTheory.majorDegrees.filter { $0.isBeginner } : MusicTheory.majorDegrees
        let target = weightedPick(from: pool, key: { "degree:\($0.index)" }, weights: wrongWeights)

        let distractors = pool.filter { $0.index != target.index }.shuffled().prefix(3)
        let allChoices = ([target] + distractors).shuffled()
        let correctIdx = allChoices.firstIndex(where: { $0.index == target.index }) ?? 0

        let chordI  = [0, 4, 7].map { MusicTheory.midiToFreq(keyMidi + $0) }
        let chordIV = [5, 9, 12].map { MusicTheory.midiToFreq(keyMidi + $0) }
        let chordV  = [7, 11, 14].map { MusicTheory.midiToFreq(keyMidi + $0) }
        let targetFreq = MusicTheory.midiToFreq(keyMidi + target.semitones)

        let events = [
            AudioNoteEvent(f: chordI,  s: 0.00, d: 0.28),
            AudioNoteEvent(f: chordIV, s: 0.30, d: 0.28),
            AudioNoteEvent(f: chordV,  s: 0.60, d: 0.28),
            AudioNoteEvent(f: chordI,  s: 0.90, d: 0.36),
            AudioNoteEvent(f: [targetFreq], s: 1.42, d: 0.85)
        ]
        let tonicOnly = [AudioNoteEvent(f: chordI, s: 0.0, d: 0.70)]

        return QuizQuestion(
            id: UUID().uuidString,
            mode: .degree,
            topicKey: "degree:\(target.index)",
            promptTitle: "功能級數（相對音高）",
            promptSubtitle: "先播 I-IV-V-I 定調，再聽最後的單音",
            beginnerTip: "練習把前面四個和弦的最後一個音記成「1 (Do)」，再把最後出現的目標音一路唱回 Do，數數看經過幾步就是第幾級！",
            visual: .label(title: "\(keyName) 大調定調", subtitle: beginnerOnly ? "新手 1～5 級（Do～Sol）" : "完整 1～7 級（Do～Ti）"),
            options: allChoices.map { $0.label },
            correctIndex: correctIdx,
            explanation: "\(keyName) 大調第 \(target.index) 級：\(target.solfege)（\(MusicTheory.noteName(for: keyMidi + target.semitones))）",
            audioPayload: encodeEvents(events),
            referenceAudioPayload: encodeEvents(tonicOnly),
            referenceButtonLabel: "主和弦"
        )
    }

    // MARK: - 6. 3-Note Melodic Dictation
    private static func makeMelodyQuestion(beginnerOnly: Bool, wrongWeights: [String: Int]) -> QuizQuestion {
        let keyMidi = Int.random(in: 60...65)
        let keyName = MusicTheory.pitchClassName(for: keyMidi)
        let pool = beginnerOnly ? MusicTheory.melodyPatterns.filter { $0.isBeginner } : MusicTheory.melodyPatterns
        let target = weightedPick(from: pool, key: { "melody:\($0.label)" }, weights: wrongWeights)

        let distractors = pool.filter { $0.label != target.label }.shuffled().prefix(3)
        let allChoices = ([target] + distractors).shuffled()
        let correctIdx = allChoices.firstIndex(of: target) ?? 0

        let tonicChord = [0, 4, 7].map { MusicTheory.midiToFreq(keyMidi + $0) }
        var events: [AudioNoteEvent] = [
            AudioNoteEvent(f: tonicChord, s: 0.0, d: 0.48)
        ]
        for (idx, deg) in target.degrees.enumerated() {
            let hz = MusicTheory.midiToFreq(keyMidi + MusicTheory.semitonesForMajorDegree(deg))
            events.append(AudioNoteEvent(f: [hz], s: 0.70 + Double(idx) * 0.36, d: 0.34))
        }

        return QuizQuestion(
            id: UUID().uuidString,
            mode: .melody,
            topicKey: "melody:\(target.label)",
            promptTitle: "3 音短旋律聽寫",
            promptSubtitle: "先播主和弦定調，再辨識 3 個旋律音",
            beginnerTip: "先抓旋律的「方向」（往上走還是往下掉），再對照第一個音是不是 1(Do) 或 5(Sol)，這是最有效的抓歌基礎訓練！",
            visual: .label(title: "\(keyName) 大調短旋律", subtitle: "主和弦 → 3 音旋律"),
            options: allChoices.map { $0.label },
            correctIndex: correctIdx,
            explanation: "\(target.label)（\(target.solfege)）",
            audioPayload: encodeEvents(events),
            referenceAudioPayload: encodeEvents([AudioNoteEvent(f: tonicChord, s: 0.0, d: 0.65)]),
            referenceButtonLabel: "主和弦"
        )
    }

    // MARK: - 7. Chord Inversions (Root / 1st / 2nd)
    private static func makeInversionQuestion(style: ChordPlayStyle, wrongWeights: [String: Int]) -> QuizQuestion {
        let isMinor = Bool.random()
        let thirdSemi = isMinor ? 3 : 4
        let qualityName = isMinor ? "小三和弦" : "大三和弦"
        let rootMidi = Int.random(in: 55...62)
        let rootName = MusicTheory.pitchClassName(for: rootMidi)

        let invSpecs: [(idx: Int, name: String, offsets: [Int], bassNoteDesc: String)] = [
            (0, "原位",    [0, thirdSemi, 7],           "根音（1）在最低音"),
            (1, "第一轉位", [thirdSemi, 7, 12],          "三音（3）在最低音"),
            (2, "第二轉位", [7, 12, 12 + thirdSemi],     "五音（5）在最低音")
        ]

        let target = weightedPick(from: invSpecs, key: { "inv:\($0.idx)" }, weights: wrongWeights)
        let freqs = target.offsets.map { MusicTheory.midiToFreq(rootMidi + $0) }
        let blockEvents = [AudioNoteEvent(f: freqs, s: 0.0, d: 1.10)]
        let arpEvents = freqs.enumerated().map { idx, hz in
            AudioNoteEvent(f: [hz], s: Double(idx) * 0.24, d: 0.72)
        }
        let events = (style == .block) ? blockEvents : arpEvents
        let bassOnly = [AudioNoteEvent(f: [freqs[0]], s: 0.0, d: 0.75)]
        let bassName = MusicTheory.noteName(for: rootMidi + target.offsets[0])

        return QuizQuestion(
            id: UUID().uuidString,
            mode: .inversion,
            topicKey: "inv:\(target.idx)",
            promptTitle: "和弦轉位辨識",
            promptSubtitle: "聽出最低音是根音、三音還是五音",
            beginnerTip: "轉位是把和弦最底下的音搬高八度：原位最穩重、第一轉位較輕盈流暢、第二轉位有想往下一和弦推進的感覺。可點「聽低音」輔助抓音！",
            visual: .label(title: "\(rootName) \(qualityName)", subtitle: "柱式／琶音皆可切換"),
            options: ["原位", "第一轉位", "第二轉位"],
            correctIndex: target.idx,
            explanation: "\(rootName) \(qualityName)\(target.name)：\(target.bassNoteDesc)（低音 \(bassName)）",
            audioPayload: encodeEvents(events),
            referenceAudioPayload: encodeEvents(bassOnly),
            referenceButtonLabel: "聽低音"
        )
    }

    // MARK: - 8. Chord Progression
    private static func makeProgressionQuestion(beginnerOnly: Bool, wrongWeights: [String: Int]) -> QuizQuestion {
        let keyMidi = Int.random(in: 60...65)
        let keyName = MusicTheory.pitchClassName(for: keyMidi)
        let pool = beginnerOnly ? MusicTheory.progressions.filter { $0.isBeginner } : MusicTheory.progressions
        let target = weightedPick(from: pool, key: { "prog:\($0.roman)" }, weights: wrongWeights)
        let distractors = pool.filter { $0.roman != target.roman }.shuffled().prefix(3)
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
            topicKey: "prog:\(target.roman)",
            promptTitle: "和弦進行聽辨",
            promptSubtitle: "聆聽 4 個和弦進行（\(keyName) 大調）",
            beginnerTip: "羅馬數字大寫（I、IV、V）代表明亮的大三和弦，小寫（ii、vi）代表憂鬱的小三和弦。先聽第一個是不是小和弦（vi）就能快速刪去選項！",
            visual: .label(title: "\(keyName) 大調進行", subtitle: "4 小節常見流行進行"),
            options: allChoices.map { $0.roman },
            correctIndex: correctIdx,
            explanation: "\(target.roman)（\(chordSymbols)）",
            audioPayload: encodeEvents(events),
            referenceAudioPayload: nil,
            referenceButtonLabel: nil
        )
    }

    // MARK: - 9. Scale / Mode
    private static func makeScaleQuestion(beginnerOnly: Bool, wrongWeights: [String: Int]) -> QuizQuestion {
        let rootMidi = Int.random(in: 60...65)
        let rootName = MusicTheory.pitchClassName(for: rootMidi)
        let pool = beginnerOnly ? MusicTheory.scales.filter { $0.isBeginner } : MusicTheory.scales
        let target = weightedPick(from: pool, key: { "scale:\($0.name)" }, weights: wrongWeights)
        let distractors = pool.filter { $0.name != target.name }.shuffled().prefix(3)
        let allChoices = ([target] + distractors).shuffled()
        let correctIdx = allChoices.firstIndex(of: target) ?? 0

        let events = target.intervals.enumerated().map { idx, semi in
            let isLast = (idx == target.intervals.count - 1)
            return AudioNoteEvent(
                f: [MusicTheory.midiToFreq(rootMidi + semi)],
                s: Double(idx) * 0.21,
                d: isLast ? 0.58 : 0.26
            )
        }

        return QuizQuestion(
            id: UUID().uuidString,
            mode: .scale,
            topicKey: "scale:\(target.name)",
            promptTitle: "音階與調式聽辨",
            promptSubtitle: "聆聽上行音階判斷調式色彩",
            beginnerTip: "先聽第 3 個音是明亮（大調系）還是憂鬱（小調系）；如果只有 5 個音階感、很有東方旋律感，就是五聲音階！",
            visual: .label(title: "\(rootName) 起音音階", subtitle: beginnerOnly ? "新手 4 種基礎音階" : "全部 9 種音階與調式"),
            options: allChoices.map { $0.name },
            correctIndex: correctIdx,
            explanation: "\(rootName) \(target.name)：\(target.description)",
            audioPayload: encodeEvents(events),
            referenceAudioPayload: nil,
            referenceButtonLabel: nil
        )
    }

    // MARK: - 10. Piano Keyboard Identification
    private static func makeKeyboardQuestion(beginnerOnly: Bool) -> QuizQuestion {
        let isChordMode = Bool.random()
        if isChordMode {
            let allCandidates: [(name: String, midis: [Int], formula: String, isBeginner: Bool)] = [
                ("C 大三",  [60, 64, 67], "C - E - G",  true),
                ("F 大三",  [65, 69, 72], "F - A - C",  true),
                ("G 大三",  [67, 71, 74], "G - B - D",  true),
                ("Am 小三", [69, 72, 76], "A - C - E",  true),
                ("Dm 小三", [62, 65, 69], "D - F - A",  true),
                ("Cm 小三", [60, 63, 67], "C - E♭ - G", false),
                ("D 大三",  [62, 66, 69], "D - F♯ - A", false),
                ("Em 小三", [64, 67, 71], "E - G - B",  false)
            ]
            let pool = beginnerOnly ? allCandidates.filter { $0.isBeginner } : allCandidates
            let target = pool.randomElement()!
            let distractors = pool.filter { $0.name != target.name }.shuffled().prefix(3)
            let allChoices = ([target] + distractors).shuffled()
            let correctIdx = allChoices.firstIndex(where: { $0.name == target.name }) ?? 0

            let freqs = target.midis.map { MusicTheory.midiToFreq($0) }
            let events = [AudioNoteEvent(f: freqs, s: 0.0, d: 1.0)]

            return QuizQuestion(
                id: UUID().uuidString,
                mode: .keyboard,
                topicKey: "kbd:\(target.name)",
                promptTitle: "鍵盤和弦辨識",
                promptSubtitle: "辨識高亮琴鍵組成的和弦",
                beginnerTip: "先找最左邊兩個黑鍵旁邊的白鍵就是 C（Do）；大三和弦根音到中音隔 4 個半音，小三和弦隔 3 個半音。",
                visual: .keyboard(midis: target.midis),
                options: allChoices.map { $0.name },
                correctIndex: correctIdx,
                explanation: "\(target.name)（\(target.formula)）",
                audioPayload: encodeEvents(events),
                referenceAudioPayload: nil,
                referenceButtonLabel: nil
            )
        } else {
            let whitePool = [60, 62, 64, 65, 67, 69, 71, 72, 74, 76]
            let allPool = Array(60...75)
            let pool = beginnerOnly ? whitePool : allPool
            let midi = pool.randomElement()!
            let targetName = MusicTheory.noteName(for: midi)

            var distractorSet = Set<String>()
            while distractorSet.count < 3 {
                let candidate = MusicTheory.noteName(for: pool.randomElement()!)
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
                topicKey: "kbd:\(targetName)",
                promptTitle: "鍵盤音名辨識",
                promptSubtitle: "辨識高亮琴鍵，可點播放試聽",
                beginnerTip: "鋼琴黑鍵是「2 顆一組、3 顆一組」交替排列：2 顆黑鍵左邊的白鍵一定是 C（Do），3 顆黑鍵左邊的白鍵一定是 F（Fa）。",
                visual: .keyboard(midis: [midi]),
                options: allChoices,
                correctIndex: correctIdx,
                explanation: "高亮琴鍵為 \(targetName)（\(MusicTheory.solfegeName(for: midi)) · \(String(format: "%.1f", freq)) Hz）",
                audioPayload: encodeEvents(events),
                referenceAudioPayload: nil,
                referenceButtonLabel: nil
            )
        }
    }
}
