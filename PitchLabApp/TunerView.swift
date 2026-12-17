import SwiftUI

struct TunerView: View {
    @StateObject private var detector = PitchDetector()
    @State private var targetMidi: Int = 69 // Default A4 (440 Hz)

    private var targetNoteName: String {
        MusicTheory.noteName(for: targetMidi)
    }

    private var targetFreq: Double {
        MusicTheory.midiToFreq(targetMidi)
    }

    private var centsAgainstTarget: Double? {
        guard detector.detectedFrequency > 0 else { return nil }
        return 1200.0 * log2(detector.detectedFrequency / targetFreq)
    }

    private var tuneColor: Color {
        guard detector.detectedFrequency > 0 else { return .secondary }
        let absCents = abs(detector.centsDeviation)
        if absCents <= 5.0 { return .green }
        if absCents <= 15.0 { return .orange }
        return .red
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Target Reference Note Picker
                VStack(spacing: 10) {
                    HStack {
                        Text("目標參考音")
                            .font(.subheadline.bold())
                        Spacer()
                        Text("\(targetNoteName)（\(String(format: "%.1f", targetFreq)) Hz）")
                            .font(.subheadline.bold().monospacedDigit())
                            .foregroundStyle(.indigo)
                    }

                    HStack(spacing: 8) {
                        Button {
                            targetMidi = max(48, targetMidi - 1)
                        } label: {
                            Image(systemName: "minus")
                                .frame(width: 40, height: 36)
                                .background(Color.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)

                        Button {
                            targetMidi = Int.random(in: 57...72)
                        } label: {
                            Text("隨機目標音")
                                .font(.caption.bold())
                                .frame(maxWidth: .infinity, minHeight: 36)
                                .background(Color.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)

                        Button {
                            targetMidi = min(84, targetMidi + 1)
                        } label: {
                            Image(systemName: "plus")
                                .frame(width: 40, height: 36)
                                .background(Color.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(.plain)

                        Button {
                            Task {
                                await ToneAudioPlayer.shared.playReferenceTone(freqHz: targetFreq, timbre: .piano)
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "play.fill")
                                Text("試聽")
                            }
                            .font(.caption.bold())
                            .padding(.horizontal, 14)
                            .frame(height: 36)
                            .background(Color.indigo, in: RoundedRectangle(cornerRadius: 8))
                            .foregroundStyle(.white)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(14)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))

                // Live Pitch Gauge Card
                VStack(spacing: 14) {
                    Text(detector.detectedNote)
                        .font(.system(size: 68, weight: .bold, design: .rounded))
                        .foregroundStyle(tuneColor)

                    Text(detector.detectedFrequency > 0 ? String(format: "%.1f Hz", detector.detectedFrequency) : "-- Hz")
                        .font(.title3.monospacedDigit())
                        .foregroundStyle(.secondary)

                    // Cents Deviation Meter (-50 to +50)
                    GeometryReader { geo in
                        let w = geo.size.width
                        let clamped = max(-50.0, min(50.0, detector.centsDeviation))
                        let ratio = (clamped + 50.0) / 100.0
                        let x = w * CGFloat(ratio)

                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.primary.opacity(0.10))
                                .frame(height: 12)

                            // Center +/-5 cents sweet spot
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.green.opacity(0.35))
                                .frame(width: w * 0.10, height: 18)
                                .offset(x: w * 0.45)

                            // Indicator needle
                            if detector.detectedFrequency > 0 {
                                Circle()
                                    .fill(tuneColor)
                                    .frame(width: 22, height: 22)
                                    .shadow(radius: 2)
                                    .offset(x: max(0, min(w - 22, x - 11)))
                                    .animation(.easeOut(duration: 0.08), value: detector.centsDeviation)
                            }
                        }
                    }
                    .frame(height: 24)
                    .padding(.horizontal, 6)

                    HStack {
                        Text("♭ -50¢")
                        Spacer()
                        Text(detector.detectedFrequency > 0 ? String(format: "%+.1f cents", detector.centsDeviation) : "0¢")
                            .font(.subheadline.bold().monospacedDigit())
                            .foregroundStyle(tuneColor)
                        Spacer()
                        Text("+50¢ ♯")
                    }
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                    if let diffTarget = centsAgainstTarget, abs(diffTarget) <= 100 {
                        let matched = abs(diffTarget) <= 8.0
                        Text(matched ? "✓ 已對準目標音 \(targetNoteName)！" : String(format: "距離目標 %@：%+.1f cents", targetNoteName, diffTarget))
                            .font(.caption.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background((matched ? Color.green : Color.indigo).opacity(0.14), in: Capsule())
                            .foregroundStyle(matched ? .green : .indigo)
                    }

                    // Live Microphone Input Level Meter
                    HStack(spacing: 8) {
                        Image(systemName: detector.isListening ? "mic.fill" : "mic.slash")
                            .font(.caption2)
                            .foregroundStyle(detector.isListening ? .teal : .secondary)
                        Text("收音音量")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color.primary.opacity(0.10))
                                Capsule()
                                    .fill(detector.inputLevel > 0.12 ? Color.teal : Color.secondary.opacity(0.5))
                                    .frame(width: max(4, geo.size.width * CGFloat(detector.inputLevel)))
                                    .animation(.easeOut(duration: 0.08), value: detector.inputLevel)
                            }
                        }
                        .frame(height: 8)
                    }
                    .padding(.top, 4)
                }
                .padding(20)
                .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))

                Text(detector.statusMessage)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Button {
                    detector.toggle()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: detector.isListening ? "stop.fill" : "mic.fill")
                        Text(detector.isListening ? "停止麥克風偵測" : "開始唱音準偵測")
                            .fontWeight(.bold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(detector.isListening ? Color.red : Color.teal, in: RoundedRectangle(cornerRadius: 14))
                    .foregroundStyle(.white)
                }
                .buttonStyle(.plain)

                Spacer()
            }
            .padding()
            .navigationTitle("唱音準調音器")
            .onDisappear {
                detector.stop()
            }
        }
    }
}
