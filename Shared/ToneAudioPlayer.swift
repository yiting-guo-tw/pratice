import Foundation
import AVFoundation

@MainActor
final class ToneAudioPlayer {
    static let shared = ToneAudioPlayer()

    private var player: AVAudioPlayer?
    private var currentToken = UUID()

    private init() {}

    func stop() {
        currentToken = UUID()
        player?.stop()
        player = nil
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

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)

            let audioPlayer = try AVAudioPlayer(data: result.data)
            audioPlayer.prepareToPlay()
            self.player = audioPlayer
            audioPlayer.play()

            // Wait for audio playback to finish so iOS doesn't suspend AudioPlaybackIntent early
            let sleepDuration = result.duration + 0.15
            let sleepNs = UInt64(max(0.1, sleepDuration) * 1_000_000_000)
            try? await Task.sleep(nanoseconds: sleepNs)

            if self.currentToken == token {
                self.player = nil
            }
        } catch {
            if self.currentToken == token {
                self.player = nil
            }
        }
    }
}
