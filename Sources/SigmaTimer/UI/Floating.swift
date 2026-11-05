import AppKit
import SwiftUI

/// The card surface for every floating panel: the desktop blurred behind, the tint and 1 px
/// edge over it, cut to the floating radius. The hosting view's ideal size drives the window.
@MainActor
enum GlassCard {
    static func install<Content: View>(_ hosting: NSHostingView<Content>, in panel: NSPanel,
                                       radius: CGFloat = DS.Radius.floating,
                                       onHover: ((Bool) -> Void)? = nil) {
        let glass = TrackingGlass()
        glass.onHover = onHover
        glass.material = .hudWindow
        glass.blendingMode = .behindWindow
        glass.state = .active
        glass.appearance = NSAppearance(named: .darkAqua)
        glass.maskImage = cornerMask(radius: radius)
        panel.contentView = glass

        let tint = NSView()
        tint.wantsLayer = true
        tint.layer?.backgroundColor = NSColor(DS.Color.floatingGlass).cgColor
        tint.layer?.borderColor = NSColor(DS.Color.borderStrong).cgColor
        tint.layer?.borderWidth = DS.Border.hairline
        tint.layer?.cornerRadius = radius
        tint.layer?.cornerCurve = .circular
        tint.layer?.masksToBounds = true
        tint.frame = glass.bounds
        tint.autoresizingMask = [.width, .height]
        glass.addSubview(tint)

        hosting.sizingOptions = [.intrinsicContentSize]
        hosting.translatesAutoresizingMaskIntoConstraints = false
        for axis in [NSLayoutConstraint.Orientation.horizontal, .vertical] {
            hosting.setContentHuggingPriority(.required, for: axis)
            hosting.setContentCompressionResistancePriority(.required, for: axis)
        }
        glass.addSubview(hosting)
        NSLayoutConstraint.activate([
            hosting.leadingAnchor.constraint(equalTo: glass.leadingAnchor),
            hosting.trailingAnchor.constraint(equalTo: glass.trailingAnchor),
            hosting.topAnchor.constraint(equalTo: glass.topAnchor),
            hosting.bottomAnchor.constraint(equalTo: glass.bottomAnchor),
        ])
    }

    /// A stretchable rounded mask: the corners stay at `radius`, the middle stretches.
    private static func cornerMask(radius: CGFloat) -> NSImage {
        let edge = radius * 2 + 1
        let image = NSImage(size: NSSize(width: edge, height: edge), flipped: false) { rect in
            NSColor.black.setFill()
            NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
            return true
        }
        image.capInsets = NSEdgeInsets(top: radius, left: radius, bottom: radius, right: radius)
        image.resizingMode = .stretch
        return image
    }
}

/// The glass, which also says when the pointer comes onto the card and leaves it. SwiftUI's
/// `.onHover` goes quiet while the app isn't in front; a tracking area set to
/// `.activeAlways` doesn't.
final class TrackingGlass: NSVisualEffectView {
    var onHover: ((Bool) -> Void)?

    override func updateTrackingAreas() {
        super.updateTrackingAreas()
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(rect: .zero, options: [.mouseEnteredAndExited, .activeAlways, .inVisibleRect],
                                       owner: self))
    }

    override func mouseEntered(with event: NSEvent) { onHover?(true) }
    override func mouseExited(with event: NSEvent) { onHover?(false) }
}

/// Whether the pointer is on the card, for the view inside it.
@MainActor
@Observable
final class HoverState {
    var isInside = false
}

/// A floating card that takes clicks but never the keyboard.
@MainActor
final class FloatingPanel: NSPanel {
    private var dragStart: (mouse: NSPoint, origin: NSPoint)?
    /// Told where the card was left after a drag, so it can open there next time.
    var onMoved: ((NSPoint) -> Void)?
    /// Whether the card is meant to be on screen; a fade-out only hides it if it still isn't.
    private var isShown = false

    init<Content: View>(content: Content, hover: HoverState? = nil) {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: DS.Material.floatingWidth, height: DS.Control.height),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        isFloatingPanel = true
        level = .statusBar
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        hidesOnDeactivate = false
        isMovableByWindowBackground = false
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true  // the window server's shadow, shaped to the card
        appearance = NSAppearance(named: .darkAqua)
        GlassCard.install(NSHostingView(rootView: content.environment(\.colorScheme, .dark)), in: self,
                          onHover: hover.map { state in { state.isInside = $0 } })
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    /// The top-right corner of the screen under the pointer.
    func placeInCorner() {
        layoutIfNeeded()
        let screen = NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) } ?? NSScreen.main
        guard let visible = screen?.visibleFrame else { return }
        let inset = DS.Material.floatingCornerInset
        setFrameOrigin(NSPoint(x: visible.maxX - frame.width - inset, y: visible.maxY - frame.height - inset))
        invalidateShadow()
    }

    /// Where the card was left, if that is still fully on a screen; otherwise the corner.
    func place(at origin: NSPoint?) {
        layoutIfNeeded()
        if let origin {
            let wanted = NSRect(origin: origin, size: frame.size)
            if NSScreen.screens.contains(where: { $0.visibleFrame.contains(wanted) }) {
                setFrameOrigin(origin)
                invalidateShadow()
                return
            }
        }
        placeInCorner()
    }

    var isPresented: Bool { isShown }

    func present() {
        isShown = true
        alphaValue = 0
        orderFrontRegardless()
        NSAnimationContext.runAnimationGroup { $0.duration = DS.Motion.fadeIn; animator().alphaValue = 1 }
    }

    func dismiss() {
        isShown = false
        NSAnimationContext.runAnimationGroup { context in
            context.duration = DS.Motion.fadeOut
            animator().alphaValue = 0
        } completionHandler: { [weak self] in
            Task { @MainActor in
                guard let self, !self.isShown else { return }
                self.orderOut(nil)
            }
        }
    }

    /// Called by the status row's drag gesture. Reads the mouse's place on screen, not the
    /// gesture's, because the gesture's own space moves with the window it is moving.
    func drag(ended: Bool) {
        let mouse = NSEvent.mouseLocation
        if ended {
            if dragStart != nil { onMoved?(frame.origin) }
            dragStart = nil
            NSCursor.openHand.set()
            return
        }
        NSCursor.closedHand.set()
        guard let start = dragStart else {
            dragStart = (mouse, frame.origin)
            return
        }
        setFrameOrigin(NSPoint(x: start.origin.x + mouse.x - start.mouse.x, y: start.origin.y + mouse.y - start.mouse.y))
    }
}

@MainActor final class PanelRef { weak var panel: FloatingPanel? }
