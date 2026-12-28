import SwiftUI

/// The length ruler: one hairline tick a minute and a mark where the length sits. Drag
/// anywhere on it to set the minutes. Under the pointer a faint ghost mark shows where a
/// press would put the length. While a timer runs it shows the minutes left and can't be
/// dragged.
struct MinuteRuler: View {
    @Binding var value: Int
    let range: ClosedRange<Int>
    var isEnabled = true

    /// The pointer's place on the ruler while it hovers, and whether a drag is under way.
    @State private var hoverX: CGFloat?
    @State private var isDragging = false

    var body: some View {
        GeometryReader { geo in
            let count = range.count
            let step = (geo.size.width - DS.Material.rulerMark) / CGFloat(max(count - 1, 1))
            let shown = min(max(value, range.lowerBound), range.upperBound)
            let ghost = isEnabled && !isDragging ? hoverX.map { index(at: $0, step: step) } : nil
            Canvas { context, size in
                for index in 0..<count {
                    let tick = CGRect(x: CGFloat(index) * step, y: 0, width: DS.Material.rulerTick, height: size.height)
                    let reached = range.lowerBound + index <= shown
                    context.fill(Path(tick), with: .color(reached ? DS.Color.dim : DS.Color.gaugeOff))
                }
                if let ghost, ghost != shown {
                    let mark = CGRect(x: CGFloat(ghost - range.lowerBound) * step, y: 0,
                                      width: DS.Material.rulerMark, height: size.height)
                    context.fill(Path(roundedRect: mark, cornerRadius: DS.Material.rulerMark / 2),
                                 with: .color(DS.Color.ghostMark))
                }
                let mark = CGRect(x: CGFloat(shown - range.lowerBound) * step, y: 0,
                                  width: DS.Material.rulerMark, height: size.height)
                context.fill(Path(roundedRect: mark, cornerRadius: DS.Material.rulerMark / 2), with: .color(DS.Color.ink))
            }
            .contentShape(Rectangle())
            .onContinuousHover { phase in
                switch phase {
                case .active(let location): hoverX = location.x
                case .ended: hoverX = nil
                }
            }
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { drag in
                    isDragging = true
                    value = index(at: drag.location.x, step: step)
                }
                .onEnded { drag in
                    isDragging = false
                    hoverX = drag.location.x
                }, isEnabled: isEnabled)
        }
        .frame(height: DS.Material.rulerHeight)
        .accessibilityElement()
        .accessibilityLabel("Length")
        .accessibilityValue("\(value) minutes")
        .accessibilityAdjustableAction { direction in
            guard isEnabled else { return }
            switch direction {
            case .increment: value = min(value + 1, range.upperBound)
            case .decrement: value = max(value - 1, range.lowerBound)
            @unknown default: break
            }
        }
    }

    /// The minute under a point on the ruler, kept inside the range.
    private func index(at x: CGFloat, step: CGFloat) -> Int {
        let index = Int((x / step).rounded())
        return min(max(range.lowerBound + index, range.lowerBound), range.upperBound)
    }
}

/// A 2 px line in ink over the gauge track with a round knob, for a 0 to 1 value such as
/// volume. Drawn by the app so it reads in ink, not the system's blue.
struct LineSlider: View {
    @Binding var value: Double
    /// Called when the knob is let go.
    var onRelease: () -> Void = {}

    var body: some View {
        GeometryReader { geo in
            let thumb = DS.Material.sliderThumb
            let travel = max(geo.size.width - thumb, 1)
            let x = travel * CGFloat(max(0, min(1, value)))
            ZStack(alignment: .leading) {
                Rectangle().fill(DS.Color.gaugeOff).frame(height: DS.Border.bar)
                Rectangle().fill(DS.Color.ink).frame(width: x + thumb / 2, height: DS.Border.bar)
                Circle().fill(DS.Color.ink).frame(width: thumb, height: thumb).offset(x: x)
            }
            .frame(height: geo.size.height)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { drag in value = Double(min(max((drag.location.x - thumb / 2) / travel, 0), 1)) }
                .onEnded { _ in onRelease() })
        }
        .frame(maxWidth: .infinity)
        .frame(height: DS.Control.height)
        .handCursor()
        .accessibilityElement()
        .accessibilityValue("\(Int((value * 100).rounded())) percent")
    }
}

/// A number of minutes between a minus and a plus, in a control's chrome. Steps by one
/// under ten minutes and by five above.
struct StepperField: View {
    @Binding var value: Int
    let range: ClosedRange<Int>

    var body: some View {
        HStack(spacing: 0) {
            AppButton(title: "", icon: "subtract", isEnabled: value > range.lowerBound, compact: true) {
                value = max(range.lowerBound, value - (value <= Prefs.fineStepsBelow ? 1 : Prefs.coarseStep))
            }
            Text("\(value)m")
                .font(DS.Font.data)
                .foregroundStyle(DS.Color.ink)
                .frame(minWidth: DS.Material.stepperValueWidth, maxWidth: .infinity)
            AppButton(title: "", icon: "add", isEnabled: value < range.upperBound, compact: true) {
                value = min(range.upperBound, value + (value < Prefs.fineStepsBelow ? 1 : Prefs.coarseStep))
            }
        }
        .padding(.horizontal, DS.Space.hair)
        .frame(height: DS.Control.height)
        .background(DS.Color.controlFill, in: RoundedRectangle(cornerRadius: DS.Radius.control))
        .overlay(RoundedRectangle(cornerRadius: DS.Radius.control).strokeBorder(DS.Color.border, lineWidth: DS.Border.hairline))
    }
}

/// One choice in a pick-one row: a radio mark and its label.
struct RadioChoice: View {
    let label: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: DS.Space.snug) {
                RadioMark(isOn: isOn)
                Text(label)
                    .font(DS.Font.body)
                    .foregroundStyle(isOn ? DS.Color.ink : DS.Color.inkSecondary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .handCursor()
    }
}
