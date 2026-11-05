import AppKit
import SwiftUI

/// What opens from the menu bar, laid out like Onigiri: the ruler, three presets and the
/// rest behind a ⋯, then Start at the left and the time at the right. Drag the ruler or
/// type the minutes, and Return starts. While a timer runs the same window controls it.
struct MenuBarWindow: View {
    let model: TimerModel
    @Environment(\.openWindow) private var openWindow
    @AppStorage(Prefs.minutesKey) private var minutes = Prefs.defaultMinutes
    @AppStorage(Prefs.presetKeys[0]) private var preset1 = Prefs.defaultPresets[0]
    @AppStorage(Prefs.presetKeys[1]) private var preset2 = Prefs.defaultPresets[1]
    @AppStorage(Prefs.presetKeys[2]) private var preset3 = Prefs.defaultPresets[2]
    /// Digits typed since the window opened.
    @State private var typed = ""
    @FocusState private var hasKeys: Bool

    private var isActive: Bool { model.phase != .idle }

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.base) {
            MinuteRuler(value: rulerValue, range: Prefs.rulerRange, isEnabled: !isActive)
            HStack(spacing: DS.Space.tight) {
                ForEach([preset1, preset2, preset3], id: \.self) { preset in
                    AppButton(title: "\(preset)m", compact: true) {
                        minutes = preset
                        start()
                    }
                }
                Spacer(minLength: 0)
                more
            }
            .padding(.horizontal, -DS.Control.padXCompact)
            if isActive {
                HStack(spacing: DS.Space.snug) {
                    status
                    Spacer(minLength: 0)
                    controls
                }
            }
            HStack(alignment: .lastTextBaseline, spacing: DS.Space.snug) {
                if !isActive { controls }
                Spacer(minLength: 0)
                Text(timeText)
                    .font(DS.Font.display)
                    .foregroundStyle(model.phase == .paused ? DS.Color.inkSecondary : DS.Color.ink)
                    .lineLimit(1)
                    .fixedSize()
            }
        }
        .padding(.horizontal, DS.Space.floatingPadX)
        .padding(.vertical, DS.Material.menuBarWindowPadY)
        .frame(width: DS.Material.timerWidth)
        .background(DS.Color.floatingGlass)
        .preferredColorScheme(.dark)
        .focusable()
        .focusEffectDisabled()
        .focused($hasKeys)
        .onKeyPress(phases: .down, action: key)
        .onAppear {
            typed = ""
            hasKeys = true
        }
    }

    // MARK: Parts

    /// The ruler holds the chosen length, or the minutes left while a timer runs.
    private var rulerValue: Binding<Int> {
        Binding(
            get: { isActive ? Int((model.remaining / 60).rounded(.up)) : minutes },
            set: { minutes = $0; typed = "" })
    }

    private var timeText: String {
        switch model.phase {
        case .idle: TimerModel.format(TimeInterval(minutes * 60))
        case .done: TimerModel.format(0)
        case .running, .paused: model.readout
        }
    }

    private var status: some View {
        HStack(spacing: DS.Space.snug) {
            StatusGlyph(kind: model.phase == .paused ? .paused : model.phase == .done ? .done : .dot)
            Eyebrow(model.phase == .paused ? "Paused" : model.phase == .done ? "Done" : "Focus", color: DS.Color.ink)
        }
    }

    @ViewBuilder private var controls: some View {
        switch model.phase {
        case .idle:
            AppButton(title: "Start", kind: .secondary, icon: "play", compact: true, action: start)
        case .running:
            AppButton(title: "Pause", kind: .secondary, icon: "pause", compact: true) { model.pause() }
            AppButton(title: "Stop", kind: .secondary, icon: "stop", compact: true) { model.stop() }
        case .paused:
            AppButton(title: "Resume", kind: .secondary, icon: "play", compact: true) { model.resume() }
            AppButton(title: "Stop", kind: .secondary, icon: "stop", compact: true) { model.stop() }
        case .done:
            AppButton(title: "Again", kind: .secondary, icon: "restart", compact: true) { model.restart() }
            AppButton(title: "Close", kind: .secondary, icon: "close", compact: true) { model.stop() }
        }
    }

    /// Settings and Quit, behind the ⋯.
    private var more: some View {
        Menu {
            if isActive {
                Button("Show the timer on screen") { Services.shared.revealWidget() }
                Divider()
            }
            Button("Settings…") {
                close()
                NSApp.activate()
                openWindow(id: "settings")
            }
            Button("Quit Sigma Timer") { NSApp.terminate(nil) }
        } label: {
            CarbonIcon(name: "overflow-menu--horizontal")
                .foregroundStyle(DS.Color.dim)
                .frame(width: DS.Control.heightCompact, height: DS.Control.heightCompact)
                .contentShape(Rectangle())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .handCursor()
    }

    // MARK: Keys

    /// Digits set the minutes as they are typed (4, then 5, is 45), Delete takes the last one
    /// back, Return starts.
    private func key(_ press: KeyPress) -> KeyPress.Result {
        if press.key == .return {
            if model.phase == .idle { start() }
            return .handled
        }
        guard model.phase == .idle else { return .ignored }
        if press.key == .delete {
            typed = String(typed.dropLast())
            if let value = Int(typed) { minutes = value }
            return .handled
        }
        guard press.characters.count == 1, press.characters.allSatisfy(\.isNumber) else { return .ignored }
        var next = typed + press.characters
        if let value = Int(next), !Prefs.typedRange.contains(value) { next = press.characters }
        guard let value = Int(next), Prefs.typedRange.contains(value) else { typed = ""; return .handled }
        typed = next
        minutes = value
        return .handled
    }

    private func start() {
        model.start(minutes: minutes)
        close()
    }

    /// Puts the menu bar window away after it has done its job.
    private func close() {
        NSApp.windows.first { $0.className.contains("MenuBarExtra") && $0.isVisible }?.close()
    }
}
