import Foundation

struct LessonAudioDemo: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let subtitle: String
    let events: [AudioNoteEvent]
    let timbre: ToneTimbre
}

struct TheoryLesson: Identifiable {
    let id: Int
    let title: String
    let subtitle: String
    let icon: String
    let bullets: [String]
    let visual: VisualHint?
    let demos: [LessonAudioDemo]
}

struct GlossaryItem: Identifiable {
    let id = UUID()
    let symbol: String
    let name: String
    let meaning: String
    let example: String
    let demoEvents: [AudioNoteEvent]?
}

enum TheoryKnowledgeBase {
    // MARK: - 6 Zero-to-Hero Playable Lessons
    static let lessons: [TheoryLesson] = [
        TheoryLesson(
            id: 1,
            title: "第 1 課：音名、半音與升降記號",
            subtitle: "看懂 C D E F G A B、♯ / ♭ 與音分 ¢",
            icon: "pianokeys",
            bullets: [
                "英文音名 C D E F G A B 就對應唱名 Do Re Mi Fa Sol La Ti；數字代表音高（C4 是中央 Do，A4 = 440Hz 是國際標準基準音）。",
                "相鄰兩顆琴鍵（含黑鍵）的距離叫「1 個半音」；「♯（升記號）」代表往上高 1 個半音，「♭（降記號）」代表往下低 1 個半音。",
                "1 個半音還可以細分成 100 個「cent（¢ 音分）」。練音準時常看到的 ±15¢，就是比標準音高或低 15% 個半音！"
            ],
            visual: .keyboard(midis: [60, 61, 62]),
            demos: [
                LessonAudioDemo(
                    title: "C4 → C♯4 → D4（連續半音）",
                    subtitle: "聽聽看 1 個半音有多近",
                    events: [
                        AudioNoteEvent(f: [MusicTheory.midiToFreq(60)], s: 0.0, d: 0.45),
                        AudioNoteEvent(f: [MusicTheory.midiToFreq(61)], s: 0.50, d: 0.45),
                        AudioNoteEvent(f: [MusicTheory.midiToFreq(62)], s: 1.00, d: 0.65)
                    ],
                    timbre: .piano
                ),
                LessonAudioDemo(
                    title: "標準 A4 vs 偏高 +20¢",
                    subtitle: "感受細微音準偏差",
                    events: [
                        AudioNoteEvent(f: [440.0], s: 0.0, d: 0.60),
                        AudioNoteEvent(f: [MusicTheory.midiToFreq(69, centsOffset: 20)], s: 0.75, d: 0.75)
                    ],
                    timbre: .sine
                )
            ]
        ),

        TheoryLesson(
            id: 2,
            title: "第 2 課：五線譜免死背口訣",
            subtitle: "秒懂高音譜號 𝄞 與低音譜號 𝄢",
            icon: "music.note",
            bullets: [
                "五線譜由下往上數共有 5 條「線」和 4 個「間」，音符越往上代表音越高。",
                "高音譜號（𝄞，又稱 G 譜號）：中間螺旋圈住第 2 條線就是 G4（Sol）。由下到上五條線口訣「E - G - B - D - F」，四個間正好拼成英文「F - A - C - E」。",
                "低音譜號（𝄢，又稱 F 譜號）：右邊兩點夾住第 4 條線就是 F3（Fa）。由下到上五條線「G - B - D - F - A」，四個間「A - C - E - G」。",
                "超出五條線的音會加上短短的「加線」，例如高音譜號下方第一條加線就是中央 C（C4）！"
            ],
            visual: .staffNote(step: 2, accidental: 0, clef: .treble),
            demos: [
                LessonAudioDemo(
                    title: "高音譜號五條線（E4-G4-B4-D5-F5）",
                    subtitle: "由低到高依序聽",
                    events: [64, 67, 71, 74, 77].enumerated().map { idx, m in
                        AudioNoteEvent(f: [MusicTheory.midiToFreq(m)], s: Double(idx) * 0.32, d: 0.35)
                    },
                    timbre: .piano
                ),
                LessonAudioDemo(
                    title: "低音譜號五條線（G2-B2-D3-F3-A3）",
                    subtitle: "渾厚的低音區",
                    events: [43, 47, 50, 53, 57].enumerated().map { idx, m in
                        AudioNoteEvent(f: [MusicTheory.midiToFreq(m)], s: Double(idx) * 0.32, d: 0.35)
                    },
                    timbre: .piano
                )
            ]
        ),

        TheoryLesson(
            id: 3,
            title: "第 3 課：音程與「名曲記憶法」",
            subtitle: "用耳熟能詳的旋律記住兩個音的距離",
            icon: "arrow.up.right",
            bullets: [
                "「音程」就是兩個音之間的距離，用相差幾個半音來定義（m = 小、M = 大、P = 純、TT = 三全音）。",
                "新手不用死背頻率，把最常用的幾個音程跟名曲開頭綁在一起，聽到旋律就能瞬間反應！",
                "進階時記得同時練習「下行音程」（由高往下掉），因為抓歌時旋律常往下走。"
            ],
            visual: nil,
            demos: [
                LessonAudioDemo(
                    title: "大三度（4 半音 · 《兩隻老虎》）",
                    subtitle: "C4 → E4 明亮親切",
                    events: [
                        AudioNoteEvent(f: [MusicTheory.midiToFreq(60)], s: 0.0, d: 0.45),
                        AudioNoteEvent(f: [MusicTheory.midiToFreq(64)], s: 0.50, d: 0.65)
                    ],
                    timbre: .piano
                ),
                LessonAudioDemo(
                    title: "純四度（5 半音 · 《結婚進行曲》）",
                    subtitle: "C4 → F4 莊嚴上揚",
                    events: [
                        AudioNoteEvent(f: [MusicTheory.midiToFreq(60)], s: 0.0, d: 0.45),
                        AudioNoteEvent(f: [MusicTheory.midiToFreq(65)], s: 0.50, d: 0.65)
                    ],
                    timbre: .piano
                ),
                LessonAudioDemo(
                    title: "純五度（7 半音 · 《小星星》開頭）",
                    subtitle: "C4 → G4 寬廣穩定",
                    events: [
                        AudioNoteEvent(f: [MusicTheory.midiToFreq(60)], s: 0.0, d: 0.45),
                        AudioNoteEvent(f: [MusicTheory.midiToFreq(67)], s: 0.50, d: 0.65)
                    ],
                    timbre: .piano
                )
            ]
        ),

        TheoryLesson(
            id: 4,
            title: "第 4 課：和弦的情緒色彩與公式",
            subtitle: "三和弦與七和弦一聽就分得出來",
            icon: "sparkles",
            bullets: [
                "三個以上的音同時發聲就是「和弦」。最基礎的是「大三和弦（1-3-5）」聽起來明亮開心，把中間音降半音就變成「小三和弦（1-♭3-5）」立刻變憂鬱溫柔。",
                "再往上疊一個音就變成「七和弦」：大七（Maj7）夢幻、屬七（7）有強烈想回到主和弦的張力、小七（m7）溫暖帶都會感。",
                "「柱式」是一起按下去，「琶音」是一個一個拆開彈，兩者組成音完全一樣！"
            ],
            visual: .keyboard(midis: [60, 64, 67]),
            demos: [
                LessonAudioDemo(
                    title: "C 大三（明亮）vs Cm 小三（憂鬱）",
                    subtitle: "只差中間 1 個半音，情緒天差地遠",
                    events: [
                        AudioNoteEvent(f: [60, 64, 67].map { MusicTheory.midiToFreq($0) }, s: 0.0, d: 0.85),
                        AudioNoteEvent(f: [60, 63, 67].map { MusicTheory.midiToFreq($0) }, s: 1.0, d: 0.95)
                    ],
                    timbre: .piano
                ),
                LessonAudioDemo(
                    title: "Cmaj7（夢幻）vs C7（屬七張力）",
                    subtitle: "聽聽看第 7 音的差別",
                    events: [
                        AudioNoteEvent(f: [60, 64, 67, 71].map { MusicTheory.midiToFreq($0) }, s: 0.0, d: 0.85),
                        AudioNoteEvent(f: [60, 64, 67, 70].map { MusicTheory.midiToFreq($0) }, s: 1.0, d: 0.95)
                    ],
                    timbre: .piano
                )
            ]
        ),

        TheoryLesson(
            id: 5,
            title: "第 5 課：相對音準與功能級數（Do～Ti）",
            subtitle: "不用絕對音感也能聽歌抓譜的秘密",
            icon: "ear.and.waveform",
            bullets: [
                "「相對音準」不是死記某個音幾 Hz，而是先用一組和弦（I–IV–V–I）建立「家（Do = 1）」的感覺，再聽每個音相對於家的位置。",
                "每個級數都有強烈個性：1 (Do) 最像回家、3 (Mi) 溫柔明亮、5 (Sol) 穩定支撐、7 (Ti) 會強烈想往上滑回 1 (Do)！",
                "每天用桌面小工具練「級數」＋「3 音旋律」，是提升抓歌能力最快的方法。"
            ],
            visual: nil,
            demos: [
                LessonAudioDemo(
                    title: "I - IV - V - I 定調終止式",
                    subtitle: "聽完最後一拍，心裡記住「這就是 Do」",
                    events: [
                        AudioNoteEvent(f: [60, 64, 67].map { MusicTheory.midiToFreq($0) }, s: 0.00, d: 0.32),
                        AudioNoteEvent(f: [65, 69, 72].map { MusicTheory.midiToFreq($0) }, s: 0.35, d: 0.32),
                        AudioNoteEvent(f: [67, 71, 74].map { MusicTheory.midiToFreq($0) }, s: 0.70, d: 0.32),
                        AudioNoteEvent(f: [60, 64, 67].map { MusicTheory.midiToFreq($0) }, s: 1.05, d: 0.65)
                    ],
                    timbre: .piano
                ),
                LessonAudioDemo(
                    title: "7 (Ti) 解決回 1 (Do)",
                    subtitle: "感受導音往回吸的張力",
                    events: [
                        AudioNoteEvent(f: [MusicTheory.midiToFreq(71)], s: 0.0, d: 0.55),
                        AudioNoteEvent(f: [MusicTheory.midiToFreq(72)], s: 0.60, d: 0.80)
                    ],
                    timbre: .piano
                )
            ]
        ),

        TheoryLesson(
            id: 6,
            title: "第 6 課：和弦轉位與流行萬用進行",
            subtitle: "看懂 I-V-vi-IV 與原位／轉位",
            icon: "arrow.triangle.2.circlepath",
            bullets: [
                "「和弦轉位」就是把最底下的音搬高八度：C 大三原位是 C-E-G，第一轉位變 E-G-C（E 在最低音），第二轉位變 G-C-E（G 在最低音）。",
                "「和弦進行」用羅馬數字表示級數：大寫（I、IV、V）是大和弦，小寫（ii、iii、vi）是小和弦。",
                "I - V - vi - IV（1-5-6-4）是流行音樂史上最萬用的進行，數百首華語與西洋金曲都用它！"
            ],
            visual: nil,
            demos: [
                LessonAudioDemo(
                    title: "C 和弦：原位 → 第一轉位 → 第二轉位",
                    subtitle: "注意最低音（Bass）越來越高",
                    events: [
                        AudioNoteEvent(f: [60, 64, 67].map { MusicTheory.midiToFreq($0) }, s: 0.0, d: 0.65),
                        AudioNoteEvent(f: [64, 67, 72].map { MusicTheory.midiToFreq($0) }, s: 0.75, d: 0.65),
                        AudioNoteEvent(f: [67, 72, 76].map { MusicTheory.midiToFreq($0) }, s: 1.50, d: 0.80)
                    ],
                    timbre: .piano
                ),
                LessonAudioDemo(
                    title: "萬用流行進行 I - V - vi - IV（C-G-Am-F）",
                    subtitle: "一聽就超耳熟的旋律基底",
                    events: [
                        AudioNoteEvent(f: [60, 64, 67].map { MusicTheory.midiToFreq($0) }, s: 0.00, d: 0.50),
                        AudioNoteEvent(f: [67, 71, 74].map { MusicTheory.midiToFreq($0) }, s: 0.55, d: 0.50),
                        AudioNoteEvent(f: [69, 72, 76].map { MusicTheory.midiToFreq($0) }, s: 1.10, d: 0.50),
                        AudioNoteEvent(f: [65, 69, 72].map { MusicTheory.midiToFreq($0) }, s: 1.65, d: 0.65)
                    ],
                    timbre: .piano
                )
            ]
        )
    ]

    // MARK: - 18-Entry Symbol Glossary
    static let glossary: [GlossaryItem] = [
        GlossaryItem(
            symbol: "♯",
            name: "升記號（Sharp）",
            meaning: "把原本的音往上提高 1 個半音（往右移一格琴鍵）。",
            example: "C♯ 就是 C 往右一格的黑鍵。",
            demoEvents: [
                AudioNoteEvent(f: [MusicTheory.midiToFreq(60)], s: 0.0, d: 0.45),
                AudioNoteEvent(f: [MusicTheory.midiToFreq(61)], s: 0.5, d: 0.60)
            ]
        ),
        GlossaryItem(
            symbol: "♭",
            name: "降記號（Flat）",
            meaning: "把原本的音往下降低 1 個半音（往左移一格琴鍵）。",
            example: "B♭ 就是 B 往左一格的黑鍵（跟 A♯ 同一顆鍵）。",
            demoEvents: [
                AudioNoteEvent(f: [MusicTheory.midiToFreq(71)], s: 0.0, d: 0.45),
                AudioNoteEvent(f: [MusicTheory.midiToFreq(70)], s: 0.5, d: 0.60)
            ]
        ),
        GlossaryItem(
            symbol: "♮",
            name: "還原記號（Natural）",
            meaning: "取消前面的 ♯ 或 ♭，回到原本的白鍵自然音。",
            example: "F♯ 加上 ♮ 後就變回一般的 F。",
            demoEvents: nil
        ),
        GlossaryItem(
            symbol: "¢ (cents)",
            name: "音分（微調單位）",
            meaning: "把 1 個半音細分成 100 份，用來衡量音準細微的偏高（+）或偏低（-）。",
            example: "±5¢ 以內人耳幾乎聽不出偏差；±15¢ 開始明顯覺得不準。",
            demoEvents: [
                AudioNoteEvent(f: [440.0], s: 0.0, d: 0.50),
                AudioNoteEvent(f: [MusicTheory.midiToFreq(69, centsOffset: 15)], s: 0.6, d: 0.65)
            ]
        ),
        GlossaryItem(
            symbol: "Hz",
            name: "赫茲（聲波頻率）",
            meaning: "每秒震動次數，數字越大音越高；頻率變兩倍就是高一個八度。",
            example: "標準音 A4 = 440 Hz，高八度 A5 = 880 Hz。",
            demoEvents: [
                AudioNoteEvent(f: [440.0], s: 0.0, d: 0.45),
                AudioNoteEvent(f: [880.0], s: 0.5, d: 0.60)
            ]
        ),
        GlossaryItem(
            symbol: "C4 / A4",
            name: "科學音高記法（音名＋八度）",
            meaning: "英文字母代表音名，數字代表在第幾個八度。C4 是鋼琴正中央的 Do。",
            example: "人聲常見範圍大約落在 C3～C5。",
            demoEvents: [AudioNoteEvent(f: [MusicTheory.midiToFreq(60)], s: 0.0, d: 0.70)]
        ),
        GlossaryItem(
            symbol: "𝄞",
            name: "高音譜號（Treble / G Clef）",
            meaning: "用於中高音旋律（右手鋼琴、人聲、小提琴）。中心螺旋繞在第 2 線 = G4。",
            example: "五線由下而上：E - G - B - D - F。",
            demoEvents: nil
        ),
        GlossaryItem(
            symbol: "𝄢",
            name: "低音譜號（Bass / F Clef）",
            meaning: "用於低音伴奏（左手鋼琴、貝斯、大提琴）。兩點夾住第 4 線 = F3。",
            example: "五線由下而上：G - B - D - F - A。",
            demoEvents: nil
        ),
        GlossaryItem(
            symbol: "m / M",
            name: "小（Minor）與 大（Major）",
            meaning: "在音程與和弦中，小寫 m 通常表示「小／較憂鬱」，大寫 M 或 Maj 表示「大／較明亮」。",
            example: "m3 = 小三度（3 半音），M3 = 大三度（4 半音）。",
            demoEvents: nil
        ),
        GlossaryItem(
            symbol: "P4 / P5 / P8",
            name: "純音程（Perfect）",
            meaning: "頻率比例最簡單、聽起來最和諧穩定的音程（純四 5 半音、純五 7 半音、純八 12 半音）。",
            example: "吉他與小提琴調弦就大量使用純四度與純五度。",
            demoEvents: [AudioNoteEvent(f: [MusicTheory.midiToFreq(60), MusicTheory.midiToFreq(67)], s: 0.0, d: 0.90)]
        ),
        GlossaryItem(
            symbol: "TT",
            name: "三全音（增四度／減五度）",
            meaning: "相差 6 個半音（剛好把一個八度切一半），聽起來有強烈懸疑與不穩定感。",
            example: "C 到 F♯ 就是三全音。",
            demoEvents: [
                AudioNoteEvent(f: [MusicTheory.midiToFreq(60)], s: 0.0, d: 0.40),
                AudioNoteEvent(f: [MusicTheory.midiToFreq(66)], s: 0.45, d: 0.65)
            ]
        ),
        GlossaryItem(
            symbol: "aug / dim",
            name: "增和弦 / 減和弦",
            meaning: "aug 把五音升半音（1-3-♯5，懸疑漂浮）；dim 把三音與五音都降半音（1-♭3-♭5，緊張急迫）。",
            example: "電影配樂常用減和弦製造緊張感。",
            demoEvents: [
                AudioNoteEvent(f: [60, 64, 68].map { MusicTheory.midiToFreq($0) }, s: 0.0, d: 0.65),
                AudioNoteEvent(f: [60, 63, 66].map { MusicTheory.midiToFreq($0) }, s: 0.75, d: 0.70)
            ]
        ),
        GlossaryItem(
            symbol: "Maj7 / 7 / m7",
            name: "常見七和弦代號",
            meaning: "在三和弦上再加第 7 音：Maj7（大七，夢幻）、單獨寫 7（屬七，想解決）、m7（小七，溫暖）。",
            example: "C7 代表 C 屬七（C-E-G-B♭），不是 C 大七！",
            demoEvents: [AudioNoteEvent(f: [60, 64, 67, 70].map { MusicTheory.midiToFreq($0) }, s: 0.0, d: 0.90)]
        ),
        GlossaryItem(
            symbol: "m7♭5",
            name: "半減七和弦（Half-Diminished）",
            meaning: "小七和弦再把第 5 音降半音（1-♭3-♭5-♭7），常出現在小調的 2-5-1 轉折裡。",
            example: "Bm7♭5 = B - D - F - A。",
            demoEvents: [AudioNoteEvent(f: [59, 62, 65, 69].map { MusicTheory.midiToFreq($0) }, s: 0.0, d: 0.90)]
        ),
        GlossaryItem(
            symbol: "I ii iii IV V vi",
            name: "級數羅馬數字",
            meaning: "代表音階第 1～6 個音建立的和弦：大寫是大三和弦，小寫是小三和弦。",
            example: "在 C 大調中，I=C、IV=F、V=G、vi=Am。",
            demoEvents: nil
        ),
        GlossaryItem(
            symbol: "原位 / 轉位",
            name: "和弦轉位（Inversion）",
            meaning: "不改變組成音，只改變「哪一個音在最底下」：原位根音在底、第一轉位三音在底、第二轉位五音在底。",
            example: "C/E 就是 C 和弦的第一轉位（E 在 Bass）。",
            demoEvents: nil
        ),
        GlossaryItem(
            symbol: "柱式 / 琶音",
            name: "和弦彈奏方式",
            meaning: "柱式（Block）是所有音同時按下；琶音（Arpeggio）是像豎琴一樣逐音依序撥出。",
            example: "聽辨和弦時，先聽柱式感受情緒，不確定再點「琶音聽」逐音拆解。",
            demoEvents: nil
        ),
        GlossaryItem(
            symbol: "上行 / 下行 / 和聲",
            name: "音程播放方向",
            meaning: "上行＝低到高、下行＝高到低、和聲＝兩音同時發聲。",
            example: "三種方向都練熟，抓歌時才不會只認得往上走的旋律。",
            demoEvents: nil
        )
    ]
}
