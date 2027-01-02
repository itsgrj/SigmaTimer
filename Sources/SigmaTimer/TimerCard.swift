import SwiftUI

/// The widget, as small as Onigiri's: the time left, and a line along the foot that fills
/// from left to right as time passes. Hover and it can be dragged from anywhere, and an X
/// shows that puts the card away while the timer keeps going. While paused the digits drop
/// to secondary ink. When time is up they read 00:00 and the card has one job, clear: no X,
/// and under the pointer the whole card lights as a single target. Nothing blinks.
struct TimerCard: View {
    let model: TimerModel
    let hover: HoverState
    let onDrag: @MainActor (_ ended: Bool) -> Void
    let onClose: @MainActor () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Text(model.phase == .done ? TimerModel.format(0) : model.readout)
                .font(DS.Font.display)
                .foregroundStyle(model.phase == .paused ? DS.Color.inkSecondary : DS.Color.ink)
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, DS.Space.floatingPadX)
                .padding(.vertical, DS.Space.floatingPadY)
                .frame(minWidth: DS.Material.widgetMinWidth)
            // The component draws ink from the leading edge, so handing it the time gone
            // makes the line fill left to right.
            TimeLeftLine(remaining: model.phase == .done ? 1 : 1 - model.fractionLeft)
        }
        .fixedSize()
        .background {
            if isLit { RoundedRectangle(cornerRadius: DS.Radius.floating).fill(DS.Color.hoverFill) }
        }
        .overlay {
            if isLit {
                RoundedRectangle(cornerRadius: DS.Radius.floating)
                    .strokeBorder(DS.Color.litEdge, lineWidth: DS.Border.hairline)
            }
        }
        .animation(DS.Motion.panel, value: isLit)
        .contentShape(Rectangle())
        .gesture(DragGesture(minimumDistance: DS.Material.dragSlop)
            .onChanged { _ in onDrag(false) }
            .onEnded { _ in onDrag(true) })
        .onTapGesture { if model.phase == .done { model.stop() } }
        .overlay(alignment: .topLeading) {
            if hover.isInside, model.phase != .done { closeButton }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(model.phase == .done ? "Time's up" : "\(model.readout) left")
        .accessibilityAddTraits(model.phase == .done ? .isButton : [])
        .accessibilityHint(model.phase == .done ? "Clears the timer" : "")
    }

    /// Time is up and the pointer is on the card: the whole card is the Clear button.
    private var isLit: Bool { model.phase == .done && hover.isInside }

    private var closeButton: some View {
        Button(action: onClose) {
            CarbonIcon(name: "close", size: DS.Control.iconSizeTiny)
                .foregroundStyle(DS.Color.inkSecondary)
                .frame(width: DS.Material.widgetCloseSize, height: DS.Material.widgetCloseSize)
                .background(DS.Color.controlFill, in: RoundedRectangle(cornerRadius: DS.Radius.chip))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(DS.Space.tight + DS.Space.hair)
        .accessibilityLabel("Close")
    }
}
