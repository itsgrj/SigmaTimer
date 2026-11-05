import Testing
@testable import SigmaTimer

@MainActor @Suite struct FormatTests {
    @Test func minutesAndSeconds() {
        #expect(TimerModel.format(25 * 60) == "25:00")
        #expect(TimerModel.format(65) == "01:05")
    }

    @Test func pastAnHour() {
        #expect(TimerModel.format(90 * 60) == "1:30:00")
    }

    @Test func partSecondsRoundUp() {
        // 0.2 s left still reads as a second, so 00:00 only shows when time is up.
        #expect(TimerModel.format(0.2) == "00:01")
        #expect(TimerModel.format(0) == "00:00")
    }
}

@Suite struct MinuteEntryTests {
    let range = 1...600

    func type(_ digits: String) -> String {
        digits.reduce("") { MinuteEntry.append($1, to: $0, range: range) }
    }

    @Test func digitsBuildANumber() {
        #expect(type("45") == "45")
        #expect(type("120") == "120")
    }

    @Test func pastTheRangeStartsOver() {
        // 601 is too long, so the 1 begins a new number.
        #expect(type("601") == "1")
    }

    @Test func leadingZeroClears() {
        #expect(type("0") == "")
        #expect(type("05") == "5")
    }
}

@MainActor @Suite struct TimerModelTests {
    @Test func startPauseResumeStop() {
        let model = TimerModel()
        var phases: [TimerModel.Phase] = []
        model.onPhaseChange = { phases.append($0) }

        model.start(minutes: 5)
        #expect(model.phase == .running)
        #expect(model.total == 300)
        #expect(model.fractionLeft > 0.99)

        model.pause()
        #expect(model.phase == .paused)
        let held = model.remaining
        model.resume()
        #expect(model.phase == .running)
        #expect(abs(model.remaining - held) < 1)

        model.stop()
        #expect(model.phase == .idle)
        #expect(model.remaining == 0)
        #expect(phases == [.running, .paused, .running, .idle])
    }

    @Test func pauseAndResumeOnlyFromTheRightPhase() {
        let model = TimerModel()
        model.pause()
        #expect(model.phase == .idle)
        model.resume()
        #expect(model.phase == .idle)
    }

    @Test func restartKeepsTheLength() {
        let model = TimerModel()
        model.start(minutes: 10)
        model.pause()
        model.restart()
        #expect(model.phase == .running)
        #expect(model.total == 600)
        model.stop()
    }
}
