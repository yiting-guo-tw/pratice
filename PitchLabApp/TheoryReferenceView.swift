import SwiftUI

struct TheoryReferenceView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("桌面小工具使用說明") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("1. 回到 iPhone 主畫面長按空白處 → 點左上角「+」")
                        Text("2. 搜尋「PitchLab」並加入大尺寸（推薦）或中尺寸小工具")
                        Text("3. 直接在桌面點「▶ 播放題目」即可出聲，點選項按鈕原地批改！")
                        Text("4. 點小工具右上角「⋯」可切換第 2 頁模式（級數／音階／進行／鍵盤）")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 4)
                }

                Section("音程速查表（半音數）") {
                    ForEach(MusicTheory.intervals, id: \.semitones) { item in
                        HStack {
                            Text(item.name)
                                .fontWeight(.medium)
                            Spacer()
                            Text(item.shortName)
                                .font(.caption.monospaced())
                                .foregroundStyle(.indigo)
                            Text("\(item.semitones) 半音")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .frame(width: 58, alignment: .trailing)
                        }
                    }
                }

                Section("常用和弦組成公式") {
                    ForEach(MusicTheory.chords, id: \.name) { chord in
                        HStack {
                            Text(chord.name)
                                .fontWeight(.medium)
                            Spacer()
                            Text(chord.formula)
                                .font(.caption.monospaced())
                                .foregroundStyle(.indigo)
                        }
                    }
                }

                Section("常見調號速查（五度圈）") {
                    ForEach(MusicTheory.keySignatures, id: \.name) { key in
                        HStack {
                            Text(key.name)
                                .fontWeight(.medium)
                            Spacer()
                            Text(key.detail)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("樂理速查")
        }
    }
}
