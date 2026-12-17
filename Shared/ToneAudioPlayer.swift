import Foundation
import AVFoundation

@MainActor
final class ToneAudioPlayer {
    static let shared = ToneAudioPlayer()

    private var player: AVAudioPlayer?
    private var currentToken = UUID()
    private var currentTempURL: URL?

    private init() {}

    func stop() {
        currentToken = UUID()
        player?.stop()
        player = nil
        cleanupTempFile()
    }

    func playEncodedPayload(_ payload: String, timbreRaw: String) async {
        let events = QuizEngine.decodeEvents(payload)
        let timbre = ToneTimbre(rawValue: timbreRaw) ?? .piano
        await play(events: events, timbre: timbre)
    }

    func playReferenceTone(freqHz: Double, timbre: ToneTimbre = .piano, duration: Double = 0.85) async {
        let events = [AudioNoteEvent(f: [freqHz], s: 0.0, d: duration)]
        await play(events: events, timbre: timbre)
    }

    func play(events: [AudioNoteEvent], timbre: ToneTimbre) async {
        guard let result = ToneSynthesizer.synthesizeWAV(events: events, timbre: timbre) else {
            return
        }

        let token = UUID()
        currentToken = token
        player?.stop()
        player = nil
        cleanupTempFile()

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("pitchlab_play_\(token.uuidString).wav")
        currentTempURL = tempURL

        let session = AVAudioSession.sharedInstance()
        let keepPlayAndRecord = (session.category == .playAndRecord)

        do {
            try result.data.write(to: tempURL, options: .atomic)

            if keepPlayAndRecord {
                try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker, .allowBluetooth])
            } else {
                // Avoid .mixWithOthers so iOS grants full background AudioPlaybackIntent priority
                try session.setCategory(.playback, mode: .default, options: [])
            }
            try session.setActive(true)

            let audioPlayer = try AVAudioPlayer(contentsOf: tempURL, fileTypeHint: AVFileType.wav.rawValue)
            audioPlayer.volume = 1.0
            audioPlayer.prepareToPlay()
            self.player = audioPlayer

            var started = audioPlayer.play()
            if !started {
                // Retry once after cleanly resetting the audio session
                try? session.setActive(false)
                try? await Task.sleep(nanoseconds: 80_000_000)
                if self.currentToken != token { return }
                try session.setActive(true)
                audioPlayer.prepareToPlay()
                started = audioPlayer.play()
            }

            if started {
                let sleepDuration = result.duration + 0.25
                let sleepNs = UInt64(max(0.15, sleepDuration) * 1_000_000_000)
                try? await Task.sleep(nanoseconds: sleepNs)
            }

            if self.currentToken == token {
                self.player?.stop()
                self.player = nil
                cleanupTempFile()
                if !keepPlayAndRecord {
                    try? session.setActive(false, options: .notifyOthersOnDeactivation)
                }
            }
        } catch {
            if self.currentToken == token {
                self.player = nil
                cleanupTempFile()
            }
        }
    }

    private func cleanupTempFile() {
        if let url = currentTempURL {
            try? FileManager.default.removeItem(at: url)
            currentTempURL = nil
        }
    }
}
