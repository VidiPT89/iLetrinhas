import AVFoundation
import LearningCore
import Observation

/// Says things aloud: a recording when there is one, otherwise the pt-PT system voice.
@Observable
final class AudioDirector {
    @ObservationIgnored private let resolver: AudioResolver
    @ObservationIgnored private let recorded: any AudioProvider
    @ObservationIgnored private let speech: SpeechAudioProvider
    @ObservationIgnored private var generation = 0
    @ObservationIgnored var slow = false
    @ObservationIgnored var volume: Float = 1
    /// Tests and screenshots run silent.
    @ObservationIgnored var muted = false

    private(set) var isSpeaking = false
    /// The range of the word being said, while a story page is read aloud.
    private(set) var spokenRange: NSRange?
    private(set) var hasPortugueseVoice: Bool

    init(library: ContentLibrary) {
        resolver = AudioResolver(library: library)
        recorded = RecordedAudioProvider()
        speech = SpeechAudioProvider()
        hasPortugueseVoice = speech.isAvailable
        speech.onWord = { [weak self] range in self?.spokenRange = range }
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.mixWithOthers])
    }

    func refreshVoice() {
        hasPortugueseVoice = speech.isAvailable
    }

    /// Says the cues one after the other. A new call interrupts whatever was being said.
    func say(_ cues: [AudioCue]) {
        Task { await sayAndWait(cues) }
    }

    func say(_ text: String) {
        say([.phrase(text)])
    }

    func sayAndWait(_ cues: [AudioCue]) async {
        stop()
        guard !muted, !cues.isEmpty else { return }
        generation += 1
        let mine = generation
        isSpeaking = true
        try? AVAudioSession.sharedInstance().setActive(true)
        for plan in Self.merged(cues.map(resolver.plan(for:)), recorded: recorded) {
            guard mine == generation else { return }
            if recorded.canPlay(plan) {
                await recorded.play(plan, slow: slow, volume: volume)
            } else if speech.canPlay(plan) {
                await speech.play(plan, slow: slow, volume: volume)
            }
        }
        if mine == generation {
            isSpeaking = false
            spokenRange = nil
        }
    }

    func stop() {
        generation += 1
        recorded.stop()
        speech.stop()
        isSpeaking = false
        spokenRange = nil
    }

    /// Joins neighbouring pieces that will be spoken by the system voice into one sentence,
    /// so "Toca na letra" + "pê" is said in one breath instead of two.
    private static func merged(_ plans: [AudioPlan], recorded: any AudioProvider) -> [AudioPlan] {
        var result: [AudioPlan] = []
        for plan in plans {
            if let last = result.last, !recorded.canPlay(last), !recorded.canPlay(plan), !last.speech.hasSuffix("."),
               !last.speech.hasSuffix("?"), !last.speech.hasSuffix("!") {
                result[result.count - 1] = AudioPlan(recordingKey: last.recordingKey + "+" + plan.recordingKey,
                                                     speech: last.speech + ", " + plan.speech)
            } else {
                result.append(plan)
            }
        }
        return result
    }
}
