import AVFoundation
import LearningCore

/// Something that can say a piece of audio aloud.
protocol AudioProvider: AnyObject {
    /// Whether this provider has what it takes to play the plan.
    func canPlay(_ plan: AudioPlan) -> Bool
    /// Plays the plan and returns when it has finished or was stopped.
    func play(_ plan: AudioPlan, slow: Bool, volume: Float) async
    func stop()
}

/// Real recordings, looked up by key in Resources/Audio/pt-PT.
final class RecordedAudioProvider: NSObject, AudioProvider, AVAudioPlayerDelegate {
    private static let extensions = ["m4a", "caf", "wav", "mp3"]
    private let directory: URL?
    private var player: AVAudioPlayer?
    private var continuation: CheckedContinuation<Void, Never>?

    init(bundle: Bundle = .main) {
        directory = bundle.resourceURL?.appendingPathComponent("Audio/pt-PT")
    }

    private func url(for key: String) -> URL? {
        guard let directory else { return nil }
        return Self.extensions.lazy
            .map { directory.appendingPathComponent(key).appendingPathExtension($0) }
            .first { FileManager.default.fileExists(atPath: $0.path) }
    }

    func canPlay(_ plan: AudioPlan) -> Bool { url(for: plan.recordingKey) != nil }

    func play(_ plan: AudioPlan, slow: Bool, volume: Float) async {
        guard let url = url(for: plan.recordingKey), let player = try? AVAudioPlayer(contentsOf: url) else { return }
        stop()
        player.enableRate = true
        player.rate = slow ? 0.8 : 1
        player.volume = volume
        player.delegate = self
        self.player = player
        await withCheckedContinuation { continuation in
            self.continuation = continuation
            if !player.play() { finish() }
        }
    }

    func stop() {
        player?.stop()
        finish()
    }

    private func finish() {
        player = nil
        continuation?.resume()
        continuation = nil
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in self.finish() }
    }
}

/// The system voice, always in European Portuguese. It never falls back to another variant of Portuguese:
/// without a pt-PT voice it stays silent and the parents are told how to install one.
final class SpeechAudioProvider: NSObject, AudioProvider, AVSpeechSynthesizerDelegate {
    static let language = "pt-PT"

    private let synthesizer = AVSpeechSynthesizer()
    private var continuation: CheckedContinuation<Void, Never>?
    /// Called with the range of the word being spoken, for highlighting a story word by word.
    var onWord: ((NSRange) -> Void)?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    /// The best installed pt-PT voice, or nil when the device has none.
    static var voice: AVSpeechSynthesisVoice? {
        let voices = AVSpeechSynthesisVoice.speechVoices().filter { $0.language == language }
        return voices.max { $0.quality.rawValue < $1.quality.rawValue }
    }

    var isAvailable: Bool { Self.voice != nil }

    func canPlay(_ plan: AudioPlan) -> Bool { isAvailable && !plan.speech.isEmpty }

    func play(_ plan: AudioPlan, slow: Bool, volume: Float) async {
        guard let voice = Self.voice else { return }
        stop()
        let utterance = AVSpeechUtterance(string: plan.speech)
        utterance.voice = voice
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * (slow ? 0.72 : 0.9)
        utterance.volume = volume
        utterance.pitchMultiplier = 1.08
        utterance.postUtteranceDelay = 0.05
        await withCheckedContinuation { continuation in
            self.continuation = continuation
            synthesizer.speak(utterance)
        }
    }

    func stop() {
        if synthesizer.isSpeaking { synthesizer.stopSpeaking(at: .immediate) }
        finish()
    }

    private func finish() {
        continuation?.resume()
        continuation = nil
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in self.finish() }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in self.finish() }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, willSpeakRangeOfSpeechString characterRange: NSRange,
                                       utterance: AVSpeechUtterance) {
        Task { @MainActor in self.onWord?(characterRange) }
    }
}
