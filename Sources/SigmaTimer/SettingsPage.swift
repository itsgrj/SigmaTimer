import ServiceManagement
import SwiftUI

/// The settings window, laid out like Onigiri's: one small window of groups, each a label
/// over its controls, split by hairlines, with Open at login at the foot. Drawn in the
/// SigmaFlow kit: the dithered lions' den behind, glass over it, Geist Pixel, Carbon icons.
struct SettingsWindow: View {
    var body: some View {
        SettingsPage()
            .padding(.top, DS.Material.settingsTopClearance)
            .frame(width: DS.Material.settingsWidth)
            .fixedSize(horizontal: false, vertical: true)
            .background { BackgroundImage().overlay(DS.Color.glass) }
            // The system's blue ring would sit on the first button whenever the window opens.
            .focusEffectDisabled()
            .preferredColorScheme(.dark)
    }
}

struct SettingsPage: View {
    @AppStorage(Prefs.soundKey) private var sound = Prefs.defaultSound
    @AppStorage(Prefs.showWidgetKey) private var showWidget = true
    @AppStorage(Prefs.autoMuteKey) private var autoMute = true
    @AppStorage(Prefs.volumeKey) private var volume = Prefs.defaultVolume
    @AppStorage(Prefs.expandedIconKey) private var expandedIcon = true
    @AppStorage(Prefs.presetKeys[0]) private var preset1 = Prefs.defaultPresets[0]
    @AppStorage(Prefs.presetKeys[1]) private var preset2 = Prefs.defaultPresets[1]
    @AppStorage(Prefs.presetKeys[2]) private var preset3 = Prefs.defaultPresets[2]
    @State private var openAtLogin = SMAppService.mainApp.status == .enabled
    private let isInstalled = Bundle.main.bundlePath.hasPrefix("/Applications/")

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            group("Timer") {
                HStack(spacing: DS.Space.snug) {
                    StepperField(value: $preset1, range: Prefs.typedRange)
                    StepperField(value: $preset2, range: Prefs.typedRange)
                    StepperField(value: $preset3, range: Prefs.typedRange)
                }
                TickRow(label: "Keep the timer on screen", isOn: $showWidget)
            }
            CardDivider()
            group("Alarm") {
                HStack(spacing: DS.Space.snug) {
                    PopupButton(selection: $sound, options: Prefs.sounds.map { ($0, $0) })
                    AppButton(title: "Play", icon: "play", isEnabled: sound != "None") { Prefs.playSound(sound) }
                }
                HStack(spacing: DS.Space.snug) {
                    CarbonIcon(name: "volume--down", size: DS.Control.iconSizeSmall)
                        .foregroundStyle(DS.Color.dim)
                    LineSlider(value: $volume) { Prefs.playSound(sound) }
                    CarbonIcon(name: "volume--up", size: DS.Control.iconSizeSmall)
                        .foregroundStyle(DS.Color.dim)
                }
                .opacity(sound == "None" ? DS.Border.disabledOpacity : 1)
                .disabled(sound == "None")
                TickRow(label: "Stop ringing after \(Int(Prefs.autoMuteAfter)) seconds", isOn: $autoMute,
                        isEnabled: sound != "None")
            }
            CardDivider()
            group("Menu bar icon") {
                HStack(spacing: DS.Space.roomy) {
                    RadioChoice(label: "Compact", isOn: !expandedIcon) { expandedIcon = false }
                    RadioChoice(label: "Expanded", isOn: expandedIcon) { expandedIcon = true }
                }
            }
            CardDivider()
            HStack(spacing: DS.Space.snug) {
                // A login item points at this copy of the app; one in a build cache would vanish.
                TickRow(label: "Open at login", isOn: $openAtLogin, isEnabled: isInstalled || openAtLogin)
                    .help(isInstalled ? "" : "Install Sigma Timer in Applications first")
                Spacer(minLength: 0)
                // Another app holds the keys; say so rather than show a shortcut that does nothing.
                if HotKey.failed {
                    CarbonIcon(name: "warning", size: DS.Control.iconSizeSmall)
                        .foregroundStyle(DS.Color.inkSecondary)
                }
                Text(HotKey.failed ? "Shortcut taken" : "Shortcut")
                    .font(DS.Font.caption)
                    .foregroundStyle(DS.Color.inkSecondary)
                    .lineLimit(1)
                    .help(HotKey.failed ? "Another app is using \(HotKey.label)" : "")
                KeyChip(text: HotKey.label)
                    .opacity(HotKey.failed ? DS.Border.disabledOpacity : 1)
            }
            .padding(.horizontal, DS.Space.pageSide)
            .padding(.vertical, DS.Space.roomy)
        }
        .onChange(of: showWidget) { _, _ in Services.shared.widgetPreferenceChanged() }
        .onChange(of: openAtLogin) { _, wanted in
            do {
                if wanted { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            } catch {
                openAtLogin = SMAppService.mainApp.status == .enabled
            }
        }
    }

    /// One group: its label, then its controls.
    private func group<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: DS.Space.base) {
            Eyebrow(title)
            content()
        }
        .padding(.horizontal, DS.Space.pageSide)
        .padding(.vertical, DS.Space.wide)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A tick box and its label, for an on or off choice that reads as a sentence.
struct TickRow: View {
    let label: String
    @Binding var isOn: Bool
    var isEnabled = true

    var body: some View {
        Button { isOn.toggle() } label: {
            HStack(spacing: DS.Space.snug) {
                TickBox(isOn: isOn)
                Text(label)
                    .font(DS.Font.body)
                    .foregroundStyle(DS.Color.ink)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : DS.Border.disabledOpacity)
        .handCursor()
    }
}
