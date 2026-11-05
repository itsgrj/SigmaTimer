import AppKit
import SwiftUI

/// A developer flag: `--snapshot-dir DIR` draws the widget in each state and the settings
/// window into PNGs, then quits. The shell can't record the screen; this is how to look.
@MainActor
enum Snapshot {
    static func render(into dir: URL) {
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let cards: [(String, TimerModel)] = [
            ("widget-running", .still(.running, minutes: 25, left: 17 * 60 + 42)),
            ("widget-paused", .still(.paused, minutes: 25, left: 9 * 60 + 5)),
            ("widget-done", .still(.done, minutes: 25, left: 0)),
            ("widget-hover", .still(.running, minutes: 5, left: 2 * 60 + 57)),
        ]
        for (name, model) in cards {
            let hover = HoverState()
            hover.isInside = name == "widget-hover"
            write(TimerCard(model: model, hover: hover, onDrag: { _ in }, onClose: {})
                .background(DS.Color.floatingGlass, in: RoundedRectangle(cornerRadius: DS.Radius.floating))
                .overlay(RoundedRectangle(cornerRadius: DS.Radius.floating)
                    .strokeBorder(DS.Color.borderStrong, lineWidth: DS.Border.hairline))
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.floating))
                .padding(DS.Space.wide)
                .background(DS.Color.bg100),
                to: dir.appendingPathComponent("\(name).png"))
        }
        let windows: [(String, TimerModel)] = [
            ("menubar-idle", TimerModel()),
            ("menubar-running", .still(.running, minutes: 25, left: 17 * 60 + 42)),
        ]
        for (name, model) in windows {
            write(MenuBarWindow(model: model)
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.floating))
                .padding(DS.Space.wide)
                .background(DS.Color.bg100),
                to: dir.appendingPathComponent("\(name).png"))
        }
        write(SettingsWindow(), to: dir.appendingPathComponent("settings.png"))
    }

    private static func write<V: View>(_ view: V, to url: URL) {
        let renderer = ImageRenderer(content: view.environment(\.colorScheme, .dark))
        renderer.scale = 2
        guard let image = renderer.nsImage,
              let tiff = image.tiffRepresentation,
              let png = NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:])
        else { print("snapshot failed: \(url.lastPathComponent)"); return }
        try? png.write(to: url)
        print("wrote \(url.path)")
    }
}
