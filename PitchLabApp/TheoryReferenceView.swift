import SwiftUI

struct TheoryReferenceView: View {
    @State private var selectedSection: Int = 0
    @State private var searchText: String = ""
    @State private var expandedLessonID: Int? = 1
    @State private var lastPressedMidi: Int? = nil

    private var filteredGlossary: [GlossaryItem] {
        let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return TheoryKnowledgeBase.glossary }
        return TheoryKnowledgeBase.glossary.filter {
            $0.symbol.localizedCaseInsensitiveContains(trimmed)
            || $0.name.localizedCaseInsensitiveContains(trimmed)
            || $0.meaning.localizedCaseInsensitiveContains(trimmed)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("樂理分頁", selection: $selectedSection) {
                    Text("入門課").tag(0)
                    Text("符號字典").tag(1)
                    Text("互動鋼琴").tag(2)
                    Text("速查表").tag(3)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 8)

                switch selectedSection {
                case 0:
                    lessonsSection
                case 1:
                    glossarySection
                case 2:
                    interactivePianoSection
                default:
                    quickCheatSheetSection
                }
            }
            .navigationTitle("樂理百科")
            .onDisappear {
                ToneAudioPlayer.shared.stop()
            }
        }
    }

    // MARK: - 1. 6 Zero-to-Hero Playable Lessons
    private var lessonsSection: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(TheoryKnowledgeBase.lessons) { lesson in
                    let isExpanded = (expandedLessonID == lesson.id)
                    VStack(alignment: .leading, spacing: 10) {
                        Button {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                expandedLessonID = isExpanded ? nil : lesson.id
                            }
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: lesson.icon)
                                    .font(.title3)
                                    .foregroundStyle(.indigo)
                                    .frame(width: 28)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(lesson.title)
                                        .font(.subheadline.bold())
                                        .foregroundStyle(.primary)
                                    Text(lesson.subtitle)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                    .font(.caption.bold())
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .buttonStyle(.plain)

                        if isExpanded {
                            Divider()

                            if let visual = lesson.visual {
                                QuestionVisualView(visual: visual, compact: false)
                            }

                            VStack(alignment: .leading, spacing: 6) {
                                ForEach(lesson.bullets, id: \.self) { bullet in
                                    HStack(alignment: .top, spacing: 6) {
                                        Text("•")
                                            .font(.caption.bold())
                                            .foregroundStyle(.indigo)
                                        Text(bullet)
                                            .font(.caption)
                                            .foregroundStyle(.primary)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                }
                            }

                            VStack(spacing: 6) {
                                ForEach(lesson.demos) { demo in
                                    Button {
                                        Task {
                                            await ToneAudioPlayer.shared.play(events: demo.events, timbre: demo.timbre)
                                        }
                                    } label: {
                                        HStack(spacing: 8) {
                                            Image(systemName: "play.circle.fill")
                                                .font(.title3)
                                                .foregroundStyle(.indigo)
                                            VStack(alignment: .leading, spacing: 1) {
                                                Text(demo.title)
                                                    .font(.caption.bold())
                                                    .foregroundStyle(.primary)
                                                Text(demo.subtitle)
                                                    .font(.caption2)
                                                    .foregroundStyle(.secondary)
                                            }
                                            Spacer()
                                        }
                                        .padding(8)
                                        .background(Color.indigo.opacity(0.09), in: RoundedRectangle(cornerRadius: 10))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                    .padding(14)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
                }
            }
            .padding()
        }
    }

    // MARK: - 2. Searchable Symbol Glossary
    private var glossarySection: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("搜尋符號或名詞（如 ♯、cents、Maj7、𝄢）", text: $searchText)
                    .font(.subheadline)
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(10)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal)

            List(filteredGlossary) { item in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(item.symbol)
                            .font(.headline.monospaced())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.indigo.opacity(0.14), in: RoundedRectangle(cornerRadius: 6))
                            .foregroundStyle(.indigo)
                        Text(item.name)
                            .font(.subheadline.bold())
                        Spacer()
                        if let events = item.demoEvents {
                            Button {
                                Task {
                                    await ToneAudioPlayer.shared.play(events: events, timbre: .piano)
                                }
                            } label: {
                                Label("聽範例", systemImage: "play.fill")
                                    .font(.caption2.bold())
                                    .padding(.horizontal, 9)
                                    .padding(.vertical, 5)
                                    .background(Color.indigo, in: Capsule())
                                    .foregroundStyle(.white)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    Text(item.meaning)
                        .font(.caption)
                        .foregroundStyle(.primary)
                    Text("例：\(item.example)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }
            .listStyle(.plain)
        }
    }

    // MARK: - 3. Interactive Mini Playable Piano
    private var interactivePianoSection: some View {
        ScrollView {
            VStack(spacing: 16) {
                VStack(spacing: 6) {
                    if let midi = lastPressedMidi {
                        let sharpName = MusicTheory.noteName(for: midi, useFlats: false)
                        let flatName = MusicTheory.noteName(for: midi, useFlats: true)
                        let display = (sharpName == flatName) ? sharpName : "\(sharpName) / \(flatName)"
                        Text(display)
                            .font(.largeTitle.bold())
                            .foregroundStyle(.indigo)
                        Text("唱名：\(MusicTheory.solfegeName(for: midi)) · 頻率：\(String(format: "%.1f", MusicTheory.midiToFreq(midi))) Hz")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                    } else {
                        Text("點按下方琴鍵發聲")
                            .font(.headline)
                            .foregroundStyle(.primary)
                        Text("認識每個音名、唱名與精確頻率")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))

                InteractivePlayableKeyboard(selectedMidi: $lastPressedMidi)
                    .frame(height: 155)

                VStack(alignment: .leading, spacing: 10) {
                    Text("一鍵對比常聽和弦與音準")
                        .font(.subheadline.bold())

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        quickSoundButton("C 大三（明亮）", midis: [60, 64, 67])
                        quickSoundButton("Cm 小三（憂鬱）", midis: [60, 63, 67])
                        quickSoundButton("Cmaj7（夢幻）", midis: [60, 64, 67, 71])
                        quickSoundButton("C7（屬七張力）", midis: [60, 64, 67, 70])
                        quickSoundButton("C 第一轉位 (E在底)", midis: [64, 67, 72])
                        quickSoundButton("C 第二轉位 (G在底)", midis: [67, 72, 76])
                    }

                    HStack(spacing: 8) {
                        Button {
                            lastPressedMidi = 69
                            Task {
                                await ToneAudioPlayer.shared.playReferenceTone(freqHz: 440.0, timbre: .sine, duration: 0.9)
                            }
                        } label: {
                            Text("▶ 標準 A4 (440 Hz)")
                                .font(.caption.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(Color.teal.opacity(0.16), in: RoundedRectangle(cornerRadius: 10))
                                .foregroundStyle(.teal)
                        }
                        .buttonStyle(.plain)

                        Button {
                            lastPressedMidi = 69
                            let sharpHz = MusicTheory.midiToFreq(69, centsOffset: 20)
                            Task {
                                await ToneAudioPlayer.shared.playReferenceTone(freqHz: sharpHz, timbre: .sine, duration: 0.9)
                            }
                        } label: {
                            Text("▶ 偏高 +20¢ 對照")
                                .font(.caption.bold())
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(Color.orange.opacity(0.16), in: RoundedRectangle(cornerRadius: 10))
                                .foregroundStyle(.orange)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(14)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
            }
            .padding()
        }
    }

    private func quickSoundButton(_ title: String, midis: [Int]) -> some View {
        Button {
            lastPressedMidi = midis.first
            let freqs = midis.map { MusicTheory.midiToFreq($0) }
            Task {
                await ToneAudioPlayer.shared.play(events: [AudioNoteEvent(f: freqs, s: 0.0, d: 1.0)], timbre: .piano)
            }
        } label: {
            Text("▶ \(title)")
                .font(.caption.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.indigo.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                .foregroundStyle(.indigo)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 4. Quick Playable Cheat Sheet & Widget Guide
    private var quickCheatSheetSection: some View {
        List {
            Section("桌面小工具操作小撇步") {
                VStack(alignment: .leading, spacing: 5) {
                    Text("• 長按桌面 → 左上角「+」→ 搜尋「PitchLab」加入大／中尺寸小工具")
                    Text("• 點右上角「⋯」可循環切換全部 10 種練習模式（共 3 頁）")
                    Text("• 點「新手 / 全題」可在新手範圍與進階題庫之間一鍵切換")
                    Text("• 答錯的音程／和弦會自動提高出現機率，幫你針對弱項加強！")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.vertical, 4)
            }

            Section("12 種音程名曲記憶表（點擊直接聽）") {
                ForEach(MusicTheory.intervals, id: \.semitones) { item in
                    Button {
                        let ev = [
                            AudioNoteEvent(f: [MusicTheory.midiToFreq(60)], s: 0.0, d: 0.45),
                            AudioNoteEvent(f: [MusicTheory.midiToFreq(60 + item.semitones)], s: 0.50, d: 0.65)
                        ]
                        Task { await ToneAudioPlayer.shared.play(events: ev, timbre: .piano) }
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(item.name)（\(item.shortName) · \(item.semitones) 半音）")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.primary)
                                Text(item.mnemonic)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "play.circle.fill")
                                .foregroundStyle(.indigo)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }

            Section("常用和弦公式（點擊直接聽）") {
                ForEach(MusicTheory.chords, id: \.name) { chord in
                    Button {
                        let freqs = chord.intervals.map { MusicTheory.midiToFreq(60 + $0) }
                        Task {
                            await ToneAudioPlayer.shared.play(events: [AudioNoteEvent(f: freqs, s: 0.0, d: 1.0)], timbre: .piano)
                        }
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(chord.name)（\(chord.shortSymbol)）")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.primary)
                                Text("\(chord.formula) · \(chord.mood)")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "play.circle.fill")
                                .foregroundStyle(.indigo)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }

            Section("常見調號速查（五度圈）") {
                ForEach(MusicTheory.keySignatures, id: \.name) { key in
                    HStack {
                        Text(key.name)
                            .font(.subheadline.weight(.medium))
                        Spacer()
                        Text(key.detail)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}

private struct InteractivePlayableKeyboard: View {
    @Binding var selectedMidi: Int?

    private let whiteMidis = [60, 62, 64, 65, 67, 69, 71, 72, 74, 76]
    private let blackKeys: [(midi: Int, offset: CGFloat)] = [
        (61, 0.68),
        (63, 1.68),
        (66, 3.68),
        (68, 4.68),
        (70, 5.68),
        (73, 7.68),
        (75, 8.68)
    ]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let whiteW = w / CGFloat(whiteMidis.count)
            let blackW = whiteW * 0.66
            let blackH = h * 0.58

            ZStack(alignment: .topLeading) {
                HStack(spacing: 2) {
                    ForEach(whiteMidis, id: \.self) { midi in
                        let isSelected = (selectedMidi == midi)
                        Button {
                            trigger(midi: midi)
                        } label: {
                            ZStack(alignment: .bottom) {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(isSelected ? Color.indigo.opacity(0.25) : Color.white)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 6)
                                            .stroke(isSelected ? Color.indigo : Color.black.opacity(0.25), lineWidth: isSelected ? 2 : 1)
                                    )
                                Text(MusicTheory.pitchClassName(for: midi))
                                    .font(.caption2.bold())
                                    .foregroundStyle(isSelected ? .indigo : .secondary)
                                    .padding(.bottom, 8)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }

                ForEach(blackKeys, id: \.midi) { key in
                    let isSelected = (selectedMidi == key.midi)
                    Button {
                        trigger(midi: key.midi)
                    } label: {
                        RoundedRectangle(cornerRadius: 5)
                            .fill(isSelected ? Color.indigo : Color.black.opacity(0.90))
                            .overlay(
                                RoundedRectangle(cornerRadius: 5)
                                    .stroke(isSelected ? Color.white : Color.clear, lineWidth: 1.5)
                            )
                    }
                    .buttonStyle(.plain)
                    .frame(width: blackW, height: blackH)
                    .offset(x: key.offset * whiteW, y: 0)
                }
            }
        }
    }

    private func trigger(midi: Int) {
        selectedMidi = midi
        let hz = MusicTheory.midiToFreq(midi)
        Task {
            await ToneAudioPlayer.shared.playReferenceTone(freqHz: hz, timbre: .piano, duration: 0.75)
        }
    }
}
