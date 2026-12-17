import Foundation
import AVFoundation

@MainActor
final class PitchDetector: ObservableObject {
    @Published var isListening: Bool = false
    @Published var detectedNote: String = "--"
    @Published var detectedMidi: Int? = nil
    @Published var detectedFrequency: Double = 0.0
    @Published var centsDeviation: Double = 0.0
    @Published var permissionDenied: Bool = false
    @Published var statusMessage: String = "點擊開始，對著麥克風唱歌或演奏樂器"

    private let engine = AVAudioEngine()
    private var smoothedCents: Double = 0.0
    private var lastMidi: Int? = nil

    func toggle() {
        if isListening {
            stop()
        } else {
            Task {
                await start()
            }
        }
    }

    func start() async {
        let granted = await AVAudioApplication.requestRecordPermission()
        guard granted else {
            permissionDenied = true
            statusMessage = "請在系統「設定 → PitchLab」開啟麥克風權限"
            return
        }
        permissionDenied = false

        do {
            ToneAudioPlayer.shared.stop()
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .allowBluetooth, .mixWithOthers])
            try session.setActive(true)

            let inputNode = engine.inputNode
            let format = inputNode.outputFormat(forBus: 0)
            let sampleRate = format.sampleRate > 0 ? format.sampleRate : 48000.0

            inputNode.removeTap(onBus: 0)
            inputNode.installTap(onBus: 0, bufferSize: 2048, format: format) { [weak self] buffer, _ in
                guard let channelData = buffer.floatChannelData?[0] else { return }
                let frameCount = Int(buffer.frameLength)
                guard frameCount >= 1024 else { return }

                var samples = [Float](repeating: 0.0, count: frameCount)
                for i in 0..<frameCount {
                    samples[i] = channelData[i]
                }

                let detected = Self.detectPitchYIN(samples: samples, sampleRate: sampleRate)
                Task { @MainActor [weak self] in
                    self?.applyDetection(freq: detected)
                }
            }

            engine.prepare()
            try engine.start()
            isListening = true
            statusMessage = "正在偵測音高…"
        } catch {
            statusMessage = "啟動麥克風失敗：\(error.localizedDescription)"
            isListening = false
        }
    }

    func stop() {
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        isListening = false
        detectedFrequency = 0.0
        detectedNote = "--"
        detectedMidi = nil
        centsDeviation = 0.0
        lastMidi = nil
        statusMessage = "已暫停偵測"
    }

    private func applyDetection(freq: Double?) {
        guard isListening else { return }
        guard let freq = freq, freq >= 65.0, freq <= 1100.0 else {
            return
        }
        let (midi, cents) = MusicTheory.freqToMidiAndCents(freq)
        if lastMidi == midi {
            smoothedCents = smoothedCents * 0.65 + cents * 0.35
        } else {
            smoothedCents = cents
            lastMidi = midi
        }
        detectedFrequency = freq
        detectedMidi = midi
        detectedNote = MusicTheory.noteName(for: midi)
        centsDeviation = smoothedCents
    }

    // YIN pitch detection (CMNDF + parabolic interpolation)
    private static func detectPitchYIN(samples: [Float], sampleRate: Double) -> Double? {
        let n = samples.count
        var energy: Float = 0.0
        for s in samples {
            energy += s * s
        }
        let rms = sqrt(energy / Float(n))
        guard rms > 0.012 else { return nil }

        let minFreq = 65.0   // ~C2
        let maxFreq = 1100.0 // ~C6
        let minTau = max(2, Int(sampleRate / maxFreq))
        let maxTau = min(n / 2 - 1, Int(sampleRate / minFreq))
        guard maxTau > minTau else { return nil }

        let halfN = n / 2
        var diff = [Float](repeating: 0.0, count: maxTau + 1)
        for tau in 1...maxTau {
            var sum: Float = 0.0
            for j in 0..<halfN {
                let d = samples[j] - samples[j + tau]
                sum += d * d
            }
            diff[tau] = sum
        }

        var cmndf = [Float](repeating: 1.0, count: maxTau + 1)
        var runningSum: Float = 0.0
        for tau in 1...maxTau {
            runningSum += diff[tau]
            if runningSum > 0.0 {
                cmndf[tau] = diff[tau] * Float(tau) / runningSum
            }
        }

        let threshold: Float = 0.15
        var bestTau = -1
        var tau = minTau
        while tau <= maxTau {
            if cmndf[tau] < threshold {
                while tau + 1 <= maxTau && cmndf[tau + 1] < cmndf[tau] {
                    tau += 1
                }
                bestTau = tau
                break
            }
            tau += 1
        }
        guard bestTau > minTau && bestTau < maxTau else { return nil }

        // Parabolic interpolation around bestTau
        let s0 = Double(cmndf[bestTau - 1])
        let s1 = Double(cmndf[bestTau])
        let s2 = Double(cmndf[bestTau + 1])
        let denom = 2.0 * (2.0 * s1 - s2 - s0)
        var refinedTau = Double(bestTau)
        if abs(denom) > 1e-6 {
            let delta = (s0 - s2) / denom
            if abs(delta) < 1.0 {
                refinedTau += delta
            }
        }
        guard refinedTau > 0 else { return nil }
        return sampleRate / refinedTau
    }
}
