import AppKit
import Observation

/// One countdown at a time: idle, running, paused, or done and waiting to be put away.
/// Time is kept against the clock, not by counting ticks, so a sleeping Mac stays right.
@MainActor
@Observable
final class TimerModel {
    enum Phase { case idle, running, paused, done }

    private(set) var phase: Phase = .idle
    private(set) var total: TimeInterval = 0
    private(set) var remaining: TimeInterval = 0

    /// Told every time the phase changes.
    @ObservationIgnored var onPhaseChange: ((Phase) -> Void)?
    /// Told whenever a timer starts, even over one that was already going.
    @ObservationIgnored var onStart: (() -> Void)?

    @ObservationIgnored private var endDate: Date?
    @ObservationIgnored private var ticker: Task<Void, Never>?

    /// 1 when the timer starts, 0 when it ends.
    var fractionLeft: Double {
        total > 0 ? max(0, min(1, remaining / total)) : 0
    }

    /// The time left as the digits show it: 25:00, or 1:30:00 past an hour.
    var readout: String { Self.format(remaining) }

    func start(minutes: Int) {
        total = TimeInterval(minutes * 60)
        remaining = total
        endDate = Date().addingTimeInterval(total)
        onStart?()
        set(.running)
        runTicker()
    }

    func pause() {
        guard phase == .running, let endDate else { return }
        remaining = max(0, endDate.timeIntervalSinceNow)
        self.endDate = nil
        ticker?.cancel()
        set(.paused)
    }

    func resume() {
        guard phase == .paused else { return }
        endDate = Date().addingTimeInterval(remaining)
        set(.running)
        runTicker()
    }

    /// Puts the timer away, running or done.
    func stop() {
        ticker?.cancel()
        endDate = nil
        remaining = 0
        set(.idle)
    }

    /// Again: the same length from the top.
    func restart() {
        start(minutes: Int((total / 60).rounded()))
    }

    private func set(_ new: Phase) {
        guard new != phase else { return }
        phase = new
        onPhaseChange?(new)
    }

    private func runTicker() {
        ticker?.cancel()
        ticker = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                self?.tick()
                try? await Task.sleep(for: .seconds(DS.Motion.tick))
            }
        }
    }

    private func tick() {
        guard phase == .running, let endDate else { return }
        remaining = max(0, endDate.timeIntervalSinceNow)
        if remaining <= 0 {
            ticker?.cancel()
            self.endDate = nil
            set(.done)
        }
    }

    static func format(_ seconds: TimeInterval) -> String {
        let whole = Int(seconds.rounded(.up))
        let h = whole / 3600, m = (whole % 3600) / 60, s = whole % 60
        return h > 0
            ? String(format: "%d:%02d:%02d", h, m, s)
            : String(format: "%02d:%02d", m, s)
    }

    /// A timer frozen in one state, for snapshots.
    static func still(_ phase: Phase, minutes: Int, left: TimeInterval) -> TimerModel {
        let model = TimerModel()
        model.total = TimeInterval(minutes * 60)
        model.remaining = left
        model.phase = phase
        return model
    }
}

/// What the person has chosen, in the app's defaults.
enum Prefs {
    static let minutesKey = "minutes"
    static let soundKey = "sound"
    static let widgetOriginKey = "widgetOrigin"
    static let showWidgetKey = "showWidget"
    static let autoMuteKey = "autoMute"
    static let volumeKey = "volume"
    static let expandedIconKey = "expandedIcon"
    static let presetKeys = ["preset1", "preset2", "preset3"]

    static let defaultMinutes = 25
    static let defaultSound = "Glass"

    /// The three one-press lengths, until the person changes them.
    static let defaultPresets = [5, 10, 25]
    static let defaultVolume = 0.5
    /// A preset steps by one minute up to ten, and by five above.
    static let fineStepsBelow = 10
    static let coarseStep = 5
    /// The ruler runs to two hours; typing and presets go up to ten.
    static let rulerRange = 1...120
    static let typedRange = 1...600
    /// When the alarm stops by itself, if it does.
    static let autoMuteAfter: TimeInterval = 5
    /// The Mac's own sounds, plus none.
    static let sounds = ["None", "Glass", "Hero", "Ping", "Purr", "Submarine", "Tink"]

    static var minutes: Int {
        let stored = UserDefaults.standard.integer(forKey: minutesKey)
        return stored > 0 ? stored : defaultMinutes
    }

    static var sound: String {
        UserDefaults.standard.string(forKey: soundKey) ?? defaultSound
    }

    /// The card on screen while a timer runs. It shows when time is up either way.
    static var showWidget: Bool {
        UserDefaults.standard.object(forKey: showWidgetKey) as? Bool ?? true
    }

    /// The alarm stops by itself after `autoMuteAfter`; otherwise it rings until stopped.
    static var autoMute: Bool {
        UserDefaults.standard.object(forKey: autoMuteKey) as? Bool ?? true
    }

    static var presets: [Int] {
        zip(presetKeys, defaultPresets).map { key, fallback in
            let stored = UserDefaults.standard.integer(forKey: key)
            return stored > 0 ? stored : fallback
        }
    }

    static var volume: Double {
        UserDefaults.standard.object(forKey: volumeKey) as? Double ?? defaultVolume
    }

    static var widgetOrigin: NSPoint? {
        get {
            guard let pair = UserDefaults.standard.array(forKey: widgetOriginKey) as? [Double], pair.count == 2
            else { return nil }
            return NSPoint(x: pair[0], y: pair[1])
        }
        set {
            if let newValue {
                UserDefaults.standard.set([Double(newValue.x), Double(newValue.y)], forKey: widgetOriginKey)
            } else {
                UserDefaults.standard.removeObject(forKey: widgetOriginKey)
            }
        }
    }

    /// Plays the chosen sound once, at the chosen volume.
    @MainActor static func playSound(_ name: String = sound) {
        guard name != "None", let sound = NSSound(named: NSSound.Name(name)) else { return }
        sound.stop()
        sound.volume = Float(volume)
        sound.play()
    }

    /// Cuts the sound off mid-ring.
    @MainActor static func stopSound() {
        NSSound(named: NSSound.Name(sound))?.stop()
    }
}
