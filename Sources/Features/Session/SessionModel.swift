import Foundation
import LearningCore
import Observation

/// One running session: which exercise is on screen and what just happened to it.
@Observable
final class SessionModel {
    enum Phase: Equatable {
        /// Waiting for an answer. `attempt` is 0 at first and 1 after a hint.
        case asking
        case correct
        case revealed
        case finished
    }

    @ObservationIgnored private let app: AppModel
    @ObservationIgnored private var engine: SessionEngine
    let unit: LearningUnit
    let started: Date

    private(set) var exercise: Exercise?
    private(set) var phase: Phase = .asking
    private(set) var hinted = false
    private(set) var message: String
    private(set) var mood: MascotMood = .talking
    private(set) var progress: Double = 0
    /// Bumped on every wrong answer, to shake the answer area.
    private(set) var wrongCount = 0
    private(set) var praise = ""
    private(set) var sticker: StickerEntry?

    init(app: AppModel, unit: LearningUnit, plan: SessionPlanner.Plan) {
        self.app = app
        self.unit = unit
        engine = SessionEngine(exercises: plan.exercises)
        started = app.clock.now
        exercise = engine.current
        message = engine.current?.prompt.text ?? ""
    }

    var summary: SessionSummary { engine.summary }
    var total: Int { engine.total }
    var index: Int { engine.index }

    /// Says the instruction of the current exercise.
    func speakPrompt() {
        guard let exercise else { return }
        mood = .talking
        message = (hinted ? exercise.hint?.text : nil) ?? exercise.prompt.text
        Task {
            await app.audio.sayAndWait(hinted ? (exercise.hint?.cues ?? exercise.prompt.cues) : exercise.prompt.cues)
            if phase == .asking { mood = .idle }
        }
    }

    func submit(_ answer: Answer) {
        guard phase == .asking, let exercise else { return }
        let feedback = engine.submit(answer)
        switch feedback {
        case let .correct(firstTry):
            if let result = engine.results.last { app.record(result) }
            phase = .correct
            mood = .cheering
            if exercise.interaction.isOpenEnded {
                app.effects.play(.pop)
                next()
                return
            }
            praise = app.library.prompts.praise.randomElement() ?? ""
            message = praise
            app.effects.play(firstTry ? .correct : .snap)
            app.haptics.success()
            Task { await app.audio.sayAndWait([.phrase(praise)] + (firstTry ? [] : exercise.reveal)) }
        case .hint:
            hinted = true
            wrongCount += 1
            mood = .encouraging
            let encourage = app.library.prompts.encourage.randomElement() ?? ""
            message = exercise.hint?.text ?? encourage
            app.effects.play(.retry)
            app.haptics.nudge()
            Task {
                await app.audio.sayAndWait([.phrase(encourage)] + (exercise.hint?.cues ?? exercise.prompt.cues))
                if phase == .asking { mood = .idle }
            }
        case .reveal:
            if let result = engine.results.last { app.record(result) }
            wrongCount += 1
            phase = .revealed
            mood = .thinking
            let reveal = app.library.prompts.reveal.randomElement() ?? ""
            message = reveal
            app.effects.play(.step)
            Task { await app.audio.sayAndWait([.phrase(reveal)] + exercise.reveal) }
        }
    }

    /// "I need help": counts as a mistake, so the first tap gives the hint and the second shows the answer.
    /// Nobody gets stuck on an exercise.
    func askForHelp() {
        guard phase == .asking, let exercise, !exercise.interaction.isOpenEnded else { return }
        submit(.acknowledged)
    }

    /// Moves on after the feedback of an exercise.
    func next() {
        app.audio.stop()
        hinted = false
        if let upcoming = engine.advance() {
            exercise = upcoming
            phase = .asking
            progress = engine.progress
            speakPrompt()
        } else {
            exercise = nil
            progress = 1
            phase = .finished
            mood = .cheering
            sticker = app.finishSession(self)
            app.effects.play(.fanfare)
            app.haptics.celebrate()
            let farewell = app.library.prompts.farewell.randomElement() ?? app.childText("ui.sessionDone")
            message = farewell
            Task { await app.audio.sayAndWait([.phrase(farewell)]) }
        }
    }

    /// Leaving early keeps everything answered so far.
    func leave() {
        app.audio.stop()
        if !engine.results.isEmpty, phase != .finished { _ = app.finishSessionEarly(self) }
    }
}

extension AppModel {
    /// Logs the time of a session that was left before the end. No sticker is given.
    func finishSessionEarly(_ session: SessionModel) -> Bool {
        guard let profile else { return false }
        store.logSession(for: profile, started: session.started, summary: session.summary, unit: session.unit)
        return true
    }
}
