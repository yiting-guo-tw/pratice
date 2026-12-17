import Foundation
import AVFoundation

private final class PitchAnalyzer: @unchecked Sendable {
    private let queue = DispatchQueue(label: "com.pitchlab.pitch.analysis", qos: .userInitiated)
    private var ringBuffer: [Float] = []
    private var samplesSinceLastAnalyze: Int = 0
    private let windowSize: Int = 2048
    private let hopSize: Int = 512

    func reset() {
        queue.async {
            self.ringBuffer.removeAll(keepingCapacity: true)
            self.samplesSinceLastAnalyze = 0
        }
    }

    func push(samples: [Float], sampleRate: Double, onResult: @escaping (Double?, Double) -> Void) {
        queue.async {
            self.ringBuffer.append(contentsOf: samples)
            if self.ringBuffer.count > self.windowSize {
                self.ringBuffer.removeFirst(self.ringBuffer.count - self.windowSize)
            }
            self.samplesSinceLastAnalyze += samples.count

            guard self.ringBuffer.count >= self.windowSize,
                  self.samplesSinceLastAnalyze >= self.hopSize else {
                // Still report live RMS level even before window fills
                let rms = Self.computeRMS(samples)
                let level = min(1.0, max(0.0, Double(rms) * 18.0))
                onResult(nil, level)
                return
            }

            self.samplesSinceLastAnalyze = 0
            let result = Self.detectPitchYIN(samples: self.ringBuffer, sampleRate: sampleRate)
            onResult(result.freq, result.level)
        }
    }

    private static func computeRMS(_ samples: [Float]) -> Float {
        guard !samples.isEmpty else { return 0 }
        var energy: Float = 0.0
        for s in samples {
            energy += s * s
        }
        return sqrt(energy / Float(samples.count))
    }

    // YIN pitch detection (CMNDF + global fallback + parabolic interpolation)
    private static func detectPitchYIN(samples: [Float], sampleRate: Double) -> (freq: Double?, level: Double) {
        let n = samples.count
        let rms = computeRMS(samples)
        let level = min(1.0, max(0.0, Double(rms) * 18.0))
        guard rms > 0.0025 else { return (nil, level) }

        let minFreq = 65.0   // ~C2
        let maxFreq = 1200.0 // ~D6
        let halfN = n / 2
        let minTau = max(2, Int(sampleRate / maxFreq))
        let maxTau = min(halfN - 1, Int(sampleRate / minFreq))
        guard maxTau > minTau else { return (nil, level) }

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

        let primaryThreshold: Float = 0.26
        var bestTau = -1
        var tau = minTau
        while tau <= maxTau {
            if cmndf[tau] < primaryThreshold {
                while tau + 1 <= maxTau && cmndf[tau + 1] < cmndf[tau] {
                    tau += 1
                }
                bestTau = tau
                break
            }
            tau += 1
        }

        // Fallback to global minimum for breathy/vibrato human singing voices
        if bestTau < 0 {
            var minVal: Float = 1.0
            var minIdx = -1
            for t in minTau...maxTau {
                if cmndf[t] < minVal {
                    minVal = cmndf[t]
                    minIdx = t
                }
            }
            if minVal < 0.40 {
                bestTau = minIdx
            }
        }

        guard bestTau > minTau && bestTau < maxTau else { return (nil, level) }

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
        guard refinedTau > 0 else { return (nil, level) }
        return (sampleRate / refinedTau, level)
    }
}

@MainActor
final class PitchDetector: ObservableObject {
    @Published var isListening: Bool = false
    @Published var detectedNote: String = "--"
    @Published var detectedMidi: Int? = nil
    @Published var detectedFrequency: Double = 0.0
    @Published var centsDeviation: Double = 0.0
    @Published var inputLevel: Double = 0.0
    @Published var permissionDenied: Bool = false
    @Published var statusMessage: String = "點擊開始，對著麥克風唱歌或演奏樂器"

    private let engine = AVAudioEngine()
    private let analyzer = PitchAnalyzer()
    private var smoothedCents: Double = 0.0
    private var lastMidi: Int? = nil
    private var lastValidPitchTime: Date? = nil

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
            engine.inputNode.removeTap(onBus: 0)
            engine.stop()
            engine.reset()
            analyzer.reset()

            let session = AVAudioSession.sharedInstance()
            try session.setCategory(
                .playAndRecord,
                mode: .default,
                options: [.defaultToSpeaker, .allowBluetooth, .mixWithOthers]
            )
            try session.setActive(true)

            let inputNode = engine.inputNode
            let analyzerRef = self.analyzer
            // Pass format: nil so CoreAudio uses the live hardware format with zero mismatch
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: nil) { [weak self] buffer, _ in
                guard let channelData = buffer.floatChannelData?[0] else { return }
                let frameCount = Int(buffer.frameLength)
                guard frameCount > 0 else { return }

                let sr = buffer.format.sampleRate > 0 ? buffer.format.sampleRate : 48000.0
                var samples = [Float](repeating: 0.0, count: frameCount)
                for i in 0..<frameCount {
                    samples[i] = channelData[i]
                }

                analyzerRef.push(samples: samples, sampleRate: sr) { freq, level in
                    Task { @MainActor [weak self] in
                        self?.applyDetection(freq: freq, level: level)
                    }
                }
            }

            engine.prepare()
            try engine.start()
            isListening = true
            lastValidPitchTime = nil
            statusMessage = "請靠近麥克風唱歌或發聲（例如持續唱「啊～」）"
        } catch {
            statusMessage = "啟動麥克風失敗：\(error.localizedDescription)"
            isListening = false
        }
    }

    func stop() {
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        analyzer.reset()
        isListening = false
        detectedFrequency = 0.0
        detectedNote = "--"
        detectedMidi = nil
        centsDeviation = 0.0
        inputLevel = 0.0
        lastMidi = nil
        lastValidPitchTime = nil
        statusMessage = "已暫停偵測"
    }

    private func applyDetection(freq: Double?, level: Double) {
        guard isListening else { return }
        inputLevel = inputLevel * 0.5 + level * 0.5

        if let freq = freq, freq >= 65.0, freq <= 1200.0 {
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
            lastValidPitchTime = Date()
            statusMessage = "已偵測到音高"
        } else if let last = lastValidPitchTime, Date().timeIntervalSince(last) > 0.8 {
            detectedFrequency = 0.0
            detectedNote = "--"
            detectedMidi = nil
            centsDeviation = 0.0
            lastMidi = nil
            lastValidPitchTime = nil
            statusMessage = "請靠近麥克風唱歌或發聲（例如持續唱「啊～」）"
        }
    }
}
