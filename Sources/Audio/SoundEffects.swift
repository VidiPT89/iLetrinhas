import AVFoundation
import CoreHaptics

enum SoundEffect {
    case tap, pop, snap, correct, retry, star, fanfare, step
}

/// Short sounds synthesised in code: soft sine tones, no audio files and nothing abrupt.
final class SoundEffects {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)
    private var buffers: [String: AVAudioPCMBuffer] = [:]
    private var ready = false
    var volume: Float = 0.7
    var muted = false

    private func prepare() -> Bool {
        if ready { return true }
        guard let format else { return false }
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
        do {
            try engine.start()
            ready = true
        } catch {
            ready = false
        }
        return ready
    }

    func play(_ effect: SoundEffect) {
        guard !muted, volume > 0.01, prepare() else { return }
        let notes: [(frequency: Double, start: Double, length: Double)]
        switch effect {
        case .tap: notes = [(660, 0, 0.06)]
        case .pop: notes = [(520, 0, 0.05), (780, 0.04, 0.07)]
        case .snap: notes = [(440, 0, 0.05), (587, 0.05, 0.08)]
        case .step: notes = [(392, 0, 0.07)]
        case .correct: notes = [(659, 0, 0.12), (880, 0.1, 0.2)]
        case .retry: notes = [(330, 0, 0.14), (294, 0.12, 0.2)]
        case .star: notes = [(784, 0, 0.1), (988, 0.09, 0.1), (1175, 0.18, 0.25)]
        case .fanfare: notes = [(523, 0, 0.14), (659, 0.13, 0.14), (784, 0.26, 0.14), (1047, 0.39, 0.45)]
        }
        let key = String(describing: effect)
        guard let buffer = buffers[key] ?? Self.render(notes, format: format) else { return }
        buffers[key] = buffer
        player.volume = volume
        player.scheduleBuffer(buffer, at: nil, options: [])
        if !player.isPlaying { player.play() }
    }

    /// Sine notes with a soft attack and a long release, so nothing clicks.
    private static func render(_ notes: [(frequency: Double, start: Double, length: Double)],
                               format: AVAudioFormat?) -> AVAudioPCMBuffer? {
        guard let format else { return nil }
        let rate = format.sampleRate
        let duration = (notes.map { $0.start + $0.length }.max() ?? 0.1) + 0.05
        let frames = AVAudioFrameCount(duration * rate)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames),
              let channel = buffer.floatChannelData?[0] else { return nil }
        buffer.frameLength = frames
        for frame in 0 ..< Int(frames) { channel[frame] = 0 }
        for note in notes {
            let first = Int(note.start * rate)
            let count = Int(note.length * rate)
            for index in 0 ..< count where first + index < Int(frames) {
                let t = Double(index) / rate
                let attack = min(1, t / 0.012)
                let release = pow(1 - Double(index) / Double(count), 1.6)
                let tone = sin(2 * .pi * note.frequency * t) + 0.25 * sin(4 * .pi * note.frequency * t)
                channel[first + index] += Float(tone * attack * release * 0.22)
            }
        }
        return buffer
    }
}

/// Gentle taps under the finger, with Core Haptics.
final class Haptics {
    private var engine: CHHapticEngine?
    var enabled = true

    private func prepare() -> CHHapticEngine? {
        guard enabled, CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return nil }
        if engine == nil {
            engine = try? CHHapticEngine()
            engine?.isAutoShutdownEnabled = true
            engine?.resetHandler = { [weak self] in
                Task { @MainActor in try? self?.engine?.start() }
            }
        }
        try? engine?.start()
        return engine
    }

    /// One tap for each (intensity, sharpness, delay).
    private func play(_ taps: [(Float, Float, TimeInterval)]) {
        guard let engine = prepare() else { return }
        let events = taps.map { tap in
            CHHapticEvent(eventType: .hapticTransient,
                          parameters: [CHHapticEventParameter(parameterID: .hapticIntensity, value: tap.0),
                                       CHHapticEventParameter(parameterID: .hapticSharpness, value: tap.1)],
                          relativeTime: tap.2)
        }
        guard let pattern = try? CHHapticPattern(events: events, parameters: []),
              let player = try? engine.makePlayer(with: pattern) else { return }
        try? player.start(atTime: CHHapticTimeImmediate)
    }

    func tap() { play([(0.45, 0.5, 0)]) }
    func success() { play([(0.6, 0.4, 0), (0.9, 0.7, 0.12)]) }
    func nudge() { play([(0.4, 0.15, 0), (0.3, 0.1, 0.1)]) }
    func celebrate() { play([(0.6, 0.5, 0), (0.7, 0.6, 0.12), (0.8, 0.7, 0.24), (1, 0.9, 0.4)]) }
    func tick() { play([(0.25, 0.8, 0)]) }
}
