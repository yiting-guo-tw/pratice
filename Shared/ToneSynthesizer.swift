import Foundation

enum ToneSynthesizer {
    private static let sampleRate: Double = 44100.0
    private static let leadInSilence: Double = 0.08

    static func synthesizeWAV(events: [AudioNoteEvent], timbre: ToneTimbre) -> (data: Data, duration: Double)? {
        guard !events.isEmpty else { return nil }

        var maxEnd: Double = 0.0
        for ev in events {
            let end = max(0.0, ev.s) + max(0.05, ev.d)
            if end > maxEnd { maxEnd = end }
        }
        let totalDuration = leadInSilence + maxEnd + 0.15
        let sampleCount = Int(ceil(totalDuration * sampleRate))
        guard sampleCount > 0 else { return nil }

        var buffer = [Float](repeating: 0.0, count: sampleCount)
        let twoPi = 2.0 * Double.pi

        // Warm electric-piano harmonic profile
        let pianoHarmonics: [(mult: Double, amp: Double, decay: Double)] = [
            (1.0, 1.00, 2.2),
            (2.0, 0.42, 3.4),
            (3.0, 0.20, 4.8),
            (4.0, 0.10, 6.2),
            (5.0, 0.05, 7.8)
        ]

        for ev in events {
            guard !ev.f.isEmpty else { continue }
            let startIdx = max(0, Int((max(0.0, ev.s) + leadInSilence) * sampleRate))
            let durSamples = max(1, Int(ev.d * sampleRate))
            let endIdx = min(sampleCount, startIdx + durSamples)
            let noteScale = 1.0 / sqrt(Double(ev.f.count))

            let attackTime = (timbre == .piano) ? 0.008 : 0.020
            let releaseTime = (timbre == .piano) ? 0.045 : 0.040
            let durSec = Double(durSamples) / sampleRate

            for i in startIdx..<endIdx {
                let t = Double(i - startIdx) / sampleRate

                // Smooth attack & release envelope (zero clicks/pops)
                let attackEnv: Double = (t < attackTime) ? (0.5 - 0.5 * cos(Double.pi * t / attackTime)) : 1.0
                let remaining = durSec - t
                let releaseEnv: Double = (remaining < releaseTime) ? max(0.0, 0.5 - 0.5 * cos(Double.pi * remaining / releaseTime)) : 1.0
                let env = attackEnv * releaseEnv

                var sampleVal: Double = 0.0
                for freq in ev.f where freq > 20.0 && freq < 16000.0 {
                    switch timbre {
                    case .sine:
                        sampleVal += sin(twoPi * freq * t)
                    case .piano:
                        for h in pianoHarmonics {
                            let hf = freq * h.mult
                            if hf < sampleRate * 0.45 {
                                sampleVal += h.amp * exp(-t * h.decay) * sin(twoPi * hf * t)
                            }
                        }
                    }
                }
                buffer[i] += Float(sampleVal * env * noteScale)
            }
        }

        // Normalize peak to 0.85 to stay crisp on iPhone speakers without clipping
        var peak: Float = 0.0
        for s in buffer {
            let a = abs(s)
            if a > peak { peak = a }
        }
        let gain: Float = (peak > 0.0001) ? (0.85 / peak) : 1.0

        let dataSize = sampleCount * 2
        let riffSize = 36 + dataSize
        var wav = Data(capacity: 44 + dataSize)

        func appendASCII(_ str: String) {
            wav.append(contentsOf: str.utf8)
        }
        func appendUInt32LE(_ v: UInt32) {
            var le = v.littleEndian
            withUnsafeBytes(of: &le) { wav.append(contentsOf: $0) }
        }
        func appendUInt16LE(_ v: UInt16) {
            var le = v.littleEndian
            withUnsafeBytes(of: &le) { wav.append(contentsOf: $0) }
        }

        appendASCII("RIFF")
        appendUInt32LE(UInt32(riffSize))
        appendASCII("WAVE")
        appendASCII("fmt ")
        appendUInt32LE(16)                      // PCM chunk size
        appendUInt16LE(1)                       // PCM format
        appendUInt16LE(1)                       // Mono
        appendUInt32LE(UInt32(sampleRate))      // Sample rate
        appendUInt32LE(UInt32(sampleRate) * 2)  // Byte rate
        appendUInt16LE(2)                       // Block align
        appendUInt16LE(16)                      // Bits per sample
        appendASCII("data")
        appendUInt32LE(UInt32(dataSize))

        for s in buffer {
            let clamped = max(-1.0, min(1.0, s * gain))
            var pcm = Int16(clamped * 32767.0).littleEndian
            withUnsafeBytes(of: &pcm) { wav.append(contentsOf: $0) }
        }

        return (wav, totalDuration)
    }
}
