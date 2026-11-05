import AppKit
import SwiftUI

@main
struct SigmaTimerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        MenuBarExtra {
            MenuBarWindow(model: Services.shared.model)
        } label: {
            MenuBarLabel(model: Services.shared.model)
        }
        .menuBarExtraStyle(.window)

        Window("Settings", id: "settings") {
            SettingsWindow()
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultLaunchBehavior(.suppressed)
        .commands { CommandGroup(replacing: .newItem) {} }
    }
}

/// The app's one timer and its widget, shared by the menu, the shortcut and the card.
@MainActor
final class Services {
    static let shared = Services()

    let model = TimerModel()
    private let ref = PanelRef()
    private let hover = HoverState()
    private lazy var panel: FloatingPanel = {
        let card = TimerCard(model: model, hover: hover,
                             onDrag: { [ref] ended in ref.panel?.drag(ended: ended) },
                             onClose: { [weak self] in self?.closeWidget() })
        let panel = FloatingPanel(content: card, hover: hover)
        panel.onMoved = { Prefs.widgetOrigin = $0 }
        ref.panel = panel
        return panel
    }()

    /// The person put the card away with its X; it stays away until time is up or a new
    /// timer starts.
    private var closedThisRun = false

    /// The sound going again and again, when it keeps ringing until it is stopped.
    private var ringing: Task<Void, Never>?

    private init() {
        model.onPhaseChange = { [weak self] phase in self?.phaseChanged(phase) }
        model.onStart = { [weak self] in self?.closedThisRun = false }
    }

    /// The card's X: away with the card, the timer keeps going. When time is up, the X puts
    /// the timer away too.
    func closeWidget() {
        if model.phase == .done { model.stop(); return }
        closedThisRun = true
        hide()
    }

    /// Brings the card back from the menu bar window.
    func revealWidget() {
        closedThisRun = false
        if model.phase != .idle { show() }
    }

    /// The shortcut: start one when there is none, pause or resume one that is going, put
    /// away one that is done.
    func shortcut() {
        switch model.phase {
        case .idle: model.start(minutes: Prefs.minutes)
        case .running: model.pause()
        case .paused: model.resume()
        case .done: model.stop()
        }
    }

    /// The on-screen card was switched on or off in Settings. Only the card follows; an alarm
    /// that is ringing carries on as it was.
    func widgetPreferenceChanged() {
        updateCard(for: model.phase)
    }

    private func phaseChanged(_ phase: TimerModel.Phase) {
        if ringing != nil { ringing?.cancel(); ringing = nil; Prefs.stopSound() }
        updateCard(for: phase)
        if phase == .done { ring() }
    }

    private func updateCard(for phase: TimerModel.Phase) {
        switch phase {
        case .idle:
            hide()
        case .running, .paused:
            if Prefs.showWidget, !closedThisRun { show() } else { hide() }
        case .done:
            // When time is up the card comes back even if it was switched off.
            show()
        }
    }

    /// Rings until the timer is put away, or for `autoMuteAfter` when that is switched on.
    private func ring() {
        let until = Prefs.autoMute ? Date().addingTimeInterval(Prefs.autoMuteAfter) : .distantFuture
        ringing = Task { @MainActor [weak self] in
            while !Task.isCancelled, self?.model.phase == .done, Date() < until {
                Prefs.playSound()
                try? await Task.sleep(for: .seconds(DS.Motion.ringGap))
            }
        }
    }

    private func show() {
        guard !panel.isPresented else { return }
        hover.isInside = false
        panel.place(at: Prefs.widgetOrigin)
        panel.present()
    }

    private func hide() {
        hover.isInside = false
        panel.dismiss()
    }
}

/// The menu bar glyph, and in the expanded style the time left beside it while a timer runs.
struct MenuBarLabel: View {
    let model: TimerModel
    @AppStorage(Prefs.expandedIconKey) private var expanded = true

    var body: some View {
        HStack(spacing: DS.Space.tight) {
            if let glyph = CarbonIconCache.nsImage(named: "timer", size: DS.Material.menuBarIcon) {
                Image(nsImage: glyph)
            }
            if expanded, model.phase == .running || model.phase == .paused {
                Text(model.readout).font(DS.Font.data)
            }
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        let args = CommandLine.arguments
        if let flag = args.firstIndex(of: "--snapshot-dir"), flag + 1 < args.count {
            Snapshot.render(into: URL(fileURLWithPath: args[flag + 1]))
            exit(0)
        }
        HotKey.register { Services.shared.shortcut() }
    }
}
