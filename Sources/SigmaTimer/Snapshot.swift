import AppKit
import SwiftUI

/// A developer flag: `--snapshot-dir DIR` draws the widget in each state and the settings
/// window into PNGs, then quits. The shell can't record the screen; this is how to look.
/// Each widget and menu window also comes as `NAME-bare.png`: the card alone on a clear
/// ground, for laying over other pictures.
@MainActor
enum Snapshot {
    static func render(into dir: URL) {
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let cards: [(String, TimerModel)] = [
            ("widget-running", .still(.running, minutes: 25, left: 17 * 60 + 42)),
            ("widget-paused", .still(.paused, minutes: 25, left: 9 * 60 + 5)),
            ("widget-done", .still(.done, minutes: 25, left: 0)),
            ("widget-hover", .still(.running, minutes: 5, left: 2 * 60 + 57)),
            ("widget-done-hover", .still(.done, minutes: 25, left: 0)),
        ]
        for (name, model) in cards {
            let hover = HoverState()
            hover.isInside = name.hasSuffix("-hover")
            let card = TimerCard(model: model, hover: hover, onDrag: { _ in }, onClose: {})
                .background(DS.Color.floatingGlass, in: RoundedRectangle(cornerRadius: DS.Radius.floating))
                .overlay(RoundedRectangle(cornerRadius: DS.Radius.floating)
                    .strokeBorder(DS.Color.borderStrong, lineWidth: DS.Border.hairline))
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.floating))
            write(card.padding(DS.Space.wide).background(DS.Color.bg100),
                  to: dir.appendingPathComponent("\(name).png"))
            write(card, to: dir.appendingPathComponent("\(name)-bare.png"))
        }
        let windows: [(String, TimerModel)] = [
            ("menubar-idle", TimerModel()),
            ("menubar-running", .still(.running, minutes: 25, left: 17 * 60 + 42)),
            ("menubar-paused", .still(.paused, minutes: 25, left: 9 * 60 + 5)),
            ("menubar-done", .still(.done, minutes: 25, left: 0)),
        ]
        for (name, model) in windows {
            let window = MenuBarWindow(model: model)
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.floating))
            write(window.padding(DS.Space.wide).background(DS.Color.bg100),
                  to: dir.appendingPathComponent("\(name).png"))
            write(window, to: dir.appendingPathComponent("\(name)-bare.png"))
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
