import AppKit
import SwiftUI

// MARK: - Icons

/// IBM Carbon icons from Resources/Icons, drawn as template images so they take the
/// surrounding foreground colour. The name is Carbon's own file name: `trash-can`,
/// `text--align--left`. A missing file draws nothing and is reported once.
struct CarbonIcon: View {
    let name: String
    var size: CGFloat = DS.Control.iconSize

    var body: some View {
        if let image = CarbonIconCache.image(named: name) {
            Image(nsImage: image)
                .renderingMode(.template)
                .resizable()
                .interpolation(.high)
                .frame(width: size, height: size)
        } else {
            Color.clear.frame(width: size, height: size)
        }
    }
}

@MainActor
enum CarbonIconCache {
    private static var cache: [String: NSImage] = [:]
    private static var missing: Set<String> = []

    static func image(named name: String) -> NSImage? {
        if let cached = cache[name] { return cached }
        guard !missing.contains(name) else { return nil }
        guard let url = Bundle.main.resourceURL?
                .appendingPathComponent("Icons", isDirectory: true)
                .appendingPathComponent("\(name).svg"),
              let image = NSImage(contentsOf: url)
        else {
            missing.insert(name)
            print("Carbon icon missing: \(name).svg")
            return nil
        }
        image.isTemplate = true
        image.size = NSSize(width: 32, height: 32)
        cache[name] = image
        return image
    }

    /// For AppKit call sites (a menu bar item) that need a sized NSImage.
    static func nsImage(named name: String, size: CGFloat) -> NSImage? {
        guard let source = image(named: name), let copy = source.copy() as? NSImage else { return nil }
        copy.size = NSSize(width: size, height: size)
        copy.isTemplate = true
        return copy
    }
}

// MARK: - Ground

/// The window's ground: the lions' den, dithered to one warm ink and drawn pixel for pixel
/// so the cells stay sharp. Falls back to near-black if the file is missing.
struct BackgroundImage: View {
    static let image: NSImage? = {
        guard let url = Bundle.main.url(forResource: "background", withExtension: "png") else { return nil }
        return NSImage(contentsOf: url)
    }()

    var body: some View {
        GeometryReader { geo in
            if let image = Self.image {
                Image(nsImage: image)
                    .resizable()
                    .interpolation(.none)
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .overlay(DS.Color.backgroundScrim)
            } else {
                DS.Color.bg100
            }
        }
        .ignoresSafeArea()
    }
}

/// Native vibrancy for the sidebar: whatever is behind blurs through, pinned dark.
/// `DS.Color.rail` is the tint laid over it.
struct RailGlass: NSViewRepresentable {
    var material: NSVisualEffectView.Material = .sidebar

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = .behindWindow
        view.state = .active
        view.appearance = NSAppearance(named: .darkAqua)
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {}
}

// MARK: - Pages

/// A page with tabs: the header and the tab strip stay put, and only what is under the
/// strip scrolls. No page scrolls as a whole.
struct PageScroll<Header: View, Content: View>: View {
    @ViewBuilder var header: Header
    @ViewBuilder var content: Content

    init(@ViewBuilder header: () -> Header, @ViewBuilder content: () -> Content) {
        self.header = header()
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: DS.Space.sectionGap) {
                header
            }
            .padding(.top, DS.Space.pageTop)
            .padding(.horizontal, DS.Space.pageSide)
            .frame(maxWidth: .infinity, alignment: .topLeading)

            ScrollView {
                VStack(alignment: .leading, spacing: DS.Space.sectionGap) {
                    content
                }
                .padding(.top, DS.Space.sectionGap)
                .padding(.horizontal, DS.Space.pageSide)
                .padding(.bottom, DS.Space.pageBottom)
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            .scrollEdgeFade()
        }
    }
}

/// A list page: the header, the search and the card's head stay put, and only the rows
/// scroll, inside their card (`CardScroll`).
struct ListPage<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.sectionGap) {
            content
        }
        .padding(.top, DS.Space.pageTop)
        .padding(.horizontal, DS.Space.pageSide)
        .padding(.bottom, DS.Space.pageBottom)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

/// The rows of a list card, scrolling inside it: as tall as the rows, never taller than
/// the room left.
struct CardScroll<Content: View>: View {
    @ViewBuilder var content: Content
    @State private var height: CGFloat = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 0) { content }
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height = $0 }
        }
        .scrollEdgeFade()
        .frame(maxHeight: height > 0 ? height : nil)
    }
}

/// Content fades out over `scrollFade` at an edge with more beyond it, and shows plainly
/// where it ends, so a list never looks cut off. A mask on the content, not a painted gradient.
private struct ScrollEdgeFade: ViewModifier {
    private struct Edges: Equatable {
        var top = false
        var bottom = false
    }

    @State private var edges = Edges()

    func body(content: Content) -> some View {
        content
            .onScrollGeometryChange(for: Edges.self) { geo in
                Edges(
                    top: geo.visibleRect.minY > 1,
                    bottom: geo.visibleRect.maxY < geo.contentSize.height - 1)
            } action: { _, new in
                withAnimation(DS.Motion.panel) { edges = new }
            }
            .mask {
                VStack(spacing: 0) {
                    LinearGradient(colors: [.black.opacity(edges.top ? 0 : 1), .black], startPoint: .top, endPoint: .bottom)
                        .frame(height: DS.Material.scrollFade)
                    Color.black
                    LinearGradient(colors: [.black, .black.opacity(edges.bottom ? 0 : 1)], startPoint: .top, endPoint: .bottom)
                        .frame(height: DS.Material.scrollFade)
                }
            }
    }
}

extension View {
    func scrollEdgeFade() -> some View { modifier(ScrollEdgeFade()) }

    /// The pointing-hand cursor over anything clickable.
    func handCursor() -> some View {
        onHover { inside in
            if inside { NSCursor.pointingHand.push() } else { NSCursor.pop() }
        }
    }
}

/// The head of every page: the title, one subtitle wrapped at about 65 characters, and at
/// most one instrument at the right.
struct PageHeader<Instrument: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder var instrument: Instrument

    init(_ title: String, subtitle: String, @ViewBuilder instrument: () -> Instrument = { EmptyView() }) {
        self.title = title
        self.subtitle = subtitle
        self.instrument = instrument()
    }

    var body: some View {
        HStack(alignment: .center, spacing: DS.Space.wide) {
            VStack(alignment: .leading, spacing: DS.Space.headerGap) {
                Text(title)
                    .font(DS.Font.title)
                    .foregroundStyle(DS.Color.ink)
                Text(subtitle)
                    .font(DS.Font.body)
                    .foregroundStyle(DS.Color.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: DS.Space.subtitleMeasure, alignment: .leading)
            }
            Spacer(minLength: 0)
            instrument
        }
        .frame(maxWidth: .infinity)
    }
}

/// Tabs under the header: labels, a 2 px underline under the open one, a rule beneath.
struct TabStrip<Tab: Hashable>: View {
    let tabs: [(Tab, String)]
    @Binding var selection: Tab

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: DS.Space.tabGap) {
                ForEach(tabs, id: \.0) { tab, label in
                    let isOpen = tab == selection
                    Button {
                        withAnimation(DS.Motion.panel) { selection = tab }
                    } label: {
                        VStack(alignment: .leading, spacing: DS.Space.tabLabelGap) {
                            Text(label)
                                .font(DS.Font.body)
                                .foregroundStyle(isOpen ? DS.Color.ink : DS.Color.inkSecondary)
                            Rectangle()
                                .fill(isOpen ? DS.Color.ink : Color.clear)
                                .frame(height: DS.Material.tabUnderline)
                        }
                        .fixedSize()
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .handCursor()
                }
            }
            CardDivider()
        }
    }
}

// MARK: - Labels

/// A section label: 12, uppercase, tracked, secondary ink. Uppercasing happens here so a
/// label can never be half-styled.
struct Eyebrow: View {
    let text: String
    var color: Color = DS.Color.inkSecondary

    init(_ text: String, color: Color = DS.Color.inkSecondary) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text.uppercased())
            .font(DS.Font.eyebrow)
            .tracking(DS.Font.eyebrowTracking)
            .foregroundStyle(color)
    }
}

/// One caption line under a row's label. Never two.
struct Caption: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(DS.Font.caption)
            .foregroundStyle(DS.Color.inkSecondary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: DS.Space.measure, alignment: .leading)
    }
}

/// An inline keyboard chip: `Right ⌥`.
struct KeyChip: View {
    let text: String

    var body: some View {
        Text(text)
            .font(DS.Font.mono)
            .foregroundStyle(DS.Color.ink)
            .padding(.horizontal, DS.Space.snug)
            .padding(.vertical, DS.Space.hair)
            .background(DS.Color.controlFill, in: RoundedRectangle(cornerRadius: DS.Radius.chip))
            .overlay(RoundedRectangle(cornerRadius: DS.Radius.chip).strokeBorder(DS.Color.border, lineWidth: DS.Border.hairline))
    }
}

/// A monospaced-digit readout: timers, counts.
struct Readout: View {
    let text: String
    var large = false

    var body: some View {
        Text(text)
            .font(large ? DS.Font.readoutLarge : DS.Font.data)
            .foregroundStyle(DS.Color.ink)
    }
}

/// An uppercase word in a thin frame: ACTIVE.
struct TagChip: View {
    let text: String

    var body: some View {
        Eyebrow(text)
            .padding(.horizontal, DS.Space.fieldLabelGap)
            .padding(.vertical, DS.Space.hair)
            .overlay(RoundedRectangle(cornerRadius: DS.Radius.chip).strokeBorder(DS.Color.border, lineWidth: DS.Border.hairline))
    }
}

// MARK: - Brand

/// The app's own icon as a rounded tile with a thin edge (on black, a black icon would vanish).
struct AppIconTile: View {
    var size: CGFloat = DS.Material.logoSize

    private static let artwork: NSImage = Bundle.main.image(forResource: "AppIcon")
        ?? NSApplication.shared.applicationIconImage

    var body: some View {
        let radius = size * DS.Radius.appIconCorner
        Image(nsImage: Self.artwork)
            .resizable()
            .interpolation(.high)
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(DS.Color.borderStrong, lineWidth: DS.Border.hairline))
            .accessibilityHidden(true)
    }
}

/// The wordmark: the icon tile, then the name as one word, the first part in the Square
/// shape and the second in the Circle shape ("Sigma" + "flow"). A one-part name passes
/// `accent: ""`.
struct Wordmark: View {
    let base: String
    var accent: String = ""

    var body: some View {
        HStack(spacing: DS.Space.wordmarkLogoGap) {
            AppIconTile()
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(base).font(DS.Font.wordmark)
                if !accent.isEmpty { Text(accent).font(DS.Font.wordmarkAccent) }
            }
        }
        .foregroundStyle(DS.Color.ink)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(base + accent)
    }
}

// MARK: - Buttons

/// The one button. Three kinds, one height, one font, so any two line up in a row.
///
/// - `secondary`: control fill with a border. The everyday button.
/// - `inverted`: light fill, dark label. At most one per screen, for the action the screen
///   exists for. Many screens have none.
/// - `tertiary`: no fill, secondary ink, fill on hover. Actions inside a row.
///
/// Danger reads through placement, never through colour.
struct AppButton: View {
    enum Kind { case inverted, secondary, tertiary }

    let title: String
    var kind: Kind = .tertiary
    var icon: String? = nil
    var trailingIcon: String? = nil
    var isEnabled = true
    /// Pins the width so a column of buttons lines up across rows.
    var fixedWidth: CGFloat? = nil
    /// The icon faint, the button still live: a switch that is off.
    var iconDimmed = false
    /// Smaller all round, for a floating panel's row of several.
    var compact = false
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: compact ? DS.Control.iconGapCompact : DS.Control.iconGap) {
                if let icon {
                    CarbonIcon(name: icon, size: compact ? DS.Control.iconSizeSmall : DS.Control.iconSize)
                        .opacity(iconDimmed ? DS.Border.disabledOpacity : 1)
                }
                // An icon-only button passes an empty title: no text, no stray gap.
                if !title.isEmpty { Text(title).font(compact ? DS.Font.caption : DS.Font.body) }
                if let trailingIcon {
                    CarbonIcon(name: trailingIcon, size: compact ? DS.Control.iconSizeSmall : DS.Control.iconSize)
                }
            }
            .padding(.horizontal, compact ? DS.Control.padXCompact : kind == .tertiary ? DS.Control.padXQuiet : DS.Control.padX)
            .frame(width: fixedWidth, height: compact ? DS.Control.heightCompact : DS.Control.height)
        }
        .buttonStyle(AppButtonStyle(kind: kind, isHovering: isHovering))
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : DS.Border.disabledOpacity)
        .onHover { isHovering = $0 }
        .handCursor()
    }
}

/// How an `AppButton` looks at rest, under the pointer, and held down. Held down is a step
/// past hover, so a press reads even when the pointer was already on the button.
private struct AppButtonStyle: ButtonStyle {
    let kind: AppButton.Kind
    let isHovering: Bool

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .foregroundStyle(labelColor(pressed: pressed))
            .background(fillColor(pressed: pressed), in: RoundedRectangle(cornerRadius: DS.Radius.control))
            .overlay {
                if kind == .secondary {
                    RoundedRectangle(cornerRadius: DS.Radius.control)
                        .strokeBorder(isHovering || pressed ? DS.Color.borderStrong : DS.Color.border,
                                      lineWidth: DS.Border.hairline)
                }
            }
            .contentShape(RoundedRectangle(cornerRadius: DS.Radius.control))
            .animation(pressed ? DS.Motion.press : DS.Motion.release, value: pressed)
    }

    private func labelColor(pressed: Bool) -> Color {
        switch kind {
        case .inverted: DS.Color.inkOnInverted
        case .secondary: DS.Color.ink
        case .tertiary: isHovering || pressed ? DS.Color.ink : DS.Color.inkSecondary
        }
    }

    private func fillColor(pressed: Bool) -> Color {
        switch kind {
        case .inverted: pressed ? DS.Color.invertedPressed : isHovering ? DS.Color.gray900 : DS.Color.gray1000
        case .secondary: pressed ? DS.Color.selectedFill : isHovering ? DS.Color.hoverFill : DS.Color.controlFill
        case .tertiary: pressed ? DS.Color.selectedFill : isHovering ? DS.Color.hoverFill : .clear
        }
    }
}

/// A Copy button that turns into "Copied" with a tick for `statusHold`, then back. No toast.
struct CopyButton: View {
    let text: String
    var title: String = "Copy"
    var kind: AppButton.Kind = .tertiary

    @State private var didCopy = false

    var body: some View {
        AppButton(title: didCopy ? "Copied" : title, kind: kind, icon: didCopy ? "checkmark" : "copy") {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(text, forType: .string)
            didCopy = true
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(DS.Motion.statusHold))
                didCopy = false
            }
        }
    }
}

/// The way in to deleting: faint text with a small bin at the very end of a list, never on a
/// row. Every press goes on to a question.
struct FaintDelete: View {
    let title: String
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        HStack {
            Spacer(minLength: 0)
            Button(action: action) {
                HStack(spacing: DS.Space.tight + DS.Space.hair) {
                    CarbonIcon(name: "trash-can", size: DS.Control.iconSizeTiny)
                    Text(title).font(DS.Font.micro)
                }
                .foregroundStyle(isHovering ? DS.Color.inkSecondary : DS.Color.dim)
                .opacity(isHovering ? 1 : DS.Material.faintOpacity)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .onHover { isHovering = $0 }
            .handCursor()
        }
        .padding(.horizontal, DS.Space.rowPadX)
        .padding(.vertical, DS.Space.roomy)
        .overlay(alignment: .top) { CardDivider() }
    }
}

// MARK: - Cards and rows

/// A section's surface: glass, a 1 px border, radius 8. Rows inside are divided by
/// `CardDivider`s that stop at the card's edge.
struct Card<Content: View, Footer: View>: View {
    @ViewBuilder var content: Content
    @ViewBuilder var footer: Footer

    init(@ViewBuilder content: () -> Content, @ViewBuilder footer: () -> Footer = { EmptyView() }) {
        self.content = content()
        self.footer = footer()
    }

    var body: some View {
        VStack(spacing: 0) {
            content
            footer
        }
        .background(DS.Color.glass, in: RoundedRectangle(cornerRadius: DS.Radius.card))
        .overlay(RoundedRectangle(cornerRadius: DS.Radius.card).strokeBorder(DS.Color.border, lineWidth: DS.Border.hairline))
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card))
    }
}

/// A card's footer bar: a hint at the left, at most two buttons at the right.
struct CardFooter<Actions: View>: View {
    let hint: String
    @ViewBuilder var actions: Actions

    var body: some View {
        HStack {
            Text(hint)
                .font(DS.Font.caption)
                .foregroundStyle(DS.Color.inkSecondary)
            Spacer()
            HStack(spacing: DS.Space.snug) { actions }
        }
        .padding(.horizontal, DS.Space.rowPadX)
        .padding(.vertical, DS.Space.rowPadY)
        .background(DS.Color.footer)
        .overlay(alignment: .top) { CardDivider() }
    }
}

/// A 1 px line between rows, inside the card.
struct CardDivider: View {
    var body: some View {
        Rectangle().fill(DS.Color.border).frame(height: DS.Border.hairline)
    }
}

/// An eyebrow over its card: one section of a page. (Not `Section`: that is SwiftUI's.)
struct PageSection<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.eyebrowGap) {
            Eyebrow(title)
            content
        }
    }
}

/// One row in a card: label, optional caption under it, optional data in secondary ink,
/// and the control in a lane at the right edge. 52 high without a caption.
struct CardRow<Control: View>: View {
    let label: String
    var caption: String? = nil
    var data: String? = nil
    var isLast = false
    @ViewBuilder var control: Control

    init(_ label: String, caption: String? = nil, data: String? = nil, isLast: Bool = false,
         @ViewBuilder control: () -> Control = { EmptyView() }) {
        self.label = label
        self.caption = caption
        self.data = data
        self.isLast = isLast
        self.control = control()
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center, spacing: DS.Space.roomy) {
                VStack(alignment: .leading, spacing: DS.Space.captionGap) {
                    Text(label)
                        .font(DS.Font.body)
                        .foregroundStyle(DS.Color.ink)
                    if let caption { Caption(caption) }
                }
                .padding(.vertical, DS.Space.rowPadY)
                Spacer(minLength: 0)
                if let data {
                    Text(data)
                        .font(DS.Font.data)
                        .foregroundStyle(DS.Color.inkSecondary)
                        .textSelection(.enabled)
                }
                control
                    .frame(minWidth: DS.Control.laneMinWidth, alignment: .trailing)
            }
            .padding(.horizontal, DS.Space.rowPadX)
            .frame(minHeight: DS.Material.cardRowHeight)
            if !isLast { CardDivider() }
        }
    }
}

/// A row whose control is a native switch, tinted the one blue.
struct ToggleRow: View {
    let label: String
    var caption: String? = nil
    @Binding var isOn: Bool
    var isEnabled = true
    var isLast = false

    var body: some View {
        CardRow(label, caption: caption, isLast: isLast) {
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .toggleStyle(.switch)
                .controlSize(.small)
                .tint(DS.Color.blue700)
                .disabled(!isEnabled)
        }
        .opacity(isEnabled ? 1 : DS.Border.disabledOpacity)
    }
}

/// The empty body of a list card: a line in ink, a centred caption, at most one button.
struct EmptyCardBody<Action: View>: View {
    let title: String
    let detail: String
    @ViewBuilder var action: Action

    init(_ title: String, detail: String, @ViewBuilder action: () -> Action = { EmptyView() }) {
        self.title = title
        self.detail = detail
        self.action = action()
    }

    var body: some View {
        VStack(spacing: DS.Space.roomy) {
            Text(title)
                .font(DS.Font.reading)
                .foregroundStyle(DS.Color.ink)
            Text(detail)
                .font(DS.Font.caption)
                .foregroundStyle(DS.Color.inkSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: DS.Space.subtitleMeasure)
            action
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DS.Space.emptyPadY)
        .padding(.horizontal, DS.Space.wide)
    }
}

/// The editor at the head of a list card: a shade lighter than the rows.
struct EditorRow<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.editorGap) {
            content
        }
        .padding(DS.Space.editorPad)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(DS.Color.editorFill)
    }
}

/// A short uppercase label above the rows of one day inside a list card.
struct DayLabel: View {
    let text: String

    var body: some View {
        Eyebrow(text)
            .padding(.horizontal, DS.Space.rowPadX)
            .padding(.top, DS.Space.dayLabelTop)
            .padding(.bottom, DS.Space.dayLabelBottom)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Fields

/// A single-line input: control fill, border, radius 6, 32 high.
struct FormField: View {
    let prompt: String
    @Binding var text: String
    var onSubmit: () -> Void = {}

    var body: some View {
        TextField(prompt, text: $text)
            .textFieldStyle(.plain)
            .font(DS.Font.body)
            .foregroundStyle(DS.Color.ink)
            .padding(.horizontal, DS.Control.fieldPadX)
            .frame(height: DS.Control.fieldHeight)
            .background(DS.Color.controlFill, in: RoundedRectangle(cornerRadius: DS.Radius.control))
            .overlay(RoundedRectangle(cornerRadius: DS.Radius.control).strokeBorder(DS.Color.border, lineWidth: DS.Border.hairline))
            .onSubmit(onSubmit)
    }
}

/// A multi-line input with the same chrome, never shorter than `fieldMinHeight`.
struct TextArea: View {
    let prompt: String
    @Binding var text: String
    var minHeight: CGFloat = DS.Control.fieldMinHeight
    var maxHeight: CGFloat? = nil

    var body: some View {
        TextEditor(text: $text)
            .font(DS.Font.body)
            .foregroundStyle(DS.Color.ink)
            .scrollContentBackground(.hidden)
            .padding(.horizontal, DS.Control.fieldPadX - DS.Space.tight)
            .padding(.vertical, DS.Control.fieldPadY)
            .frame(minHeight: minHeight, maxHeight: maxHeight)
            .background(DS.Color.controlFill, in: RoundedRectangle(cornerRadius: DS.Radius.control))
            .overlay(RoundedRectangle(cornerRadius: DS.Radius.control).strokeBorder(DS.Color.border, lineWidth: DS.Border.hairline))
            .overlay(alignment: .topLeading) {
                if text.isEmpty {
                    Text(prompt)
                        .font(DS.Font.body)
                        .foregroundStyle(DS.Color.placeholder)
                        .padding(.horizontal, DS.Control.fieldPadX)
                        .padding(.vertical, DS.Control.fieldPadY)
                        .allowsHitTesting(false)
                }
            }
    }
}

/// An eyebrow over a field.
struct LabeledField<Field: View>: View {
    let label: String
    @ViewBuilder var field: Field

    var body: some View {
        VStack(alignment: .leading, spacing: DS.Space.fieldLabelGap) {
            Eyebrow(label)
            field
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// The search box at the head of a list page: a magnifier, the field, a clear button.
struct SearchBox: View {
    @Binding var text: String
    let placeholder: String

    var body: some View {
        HStack(spacing: DS.Space.snug) {
            CarbonIcon(name: "search", size: DS.Control.iconSizeSmall)
                .foregroundStyle(DS.Color.dim)
            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .font(DS.Font.body)
                .foregroundStyle(DS.Color.ink)
            if !text.isEmpty {
                Button { text = "" } label: {
                    CarbonIcon(name: "close", size: DS.Control.iconSizeTiny)
                        .foregroundStyle(DS.Color.inkSecondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, DS.Control.fieldPadX)
        .frame(width: DS.Material.searchWidth, height: DS.Control.fieldHeight)
        .background(DS.Color.controlFill, in: RoundedRectangle(cornerRadius: DS.Radius.control))
        .overlay(RoundedRectangle(cornerRadius: DS.Radius.control).strokeBorder(DS.Color.border, lineWidth: DS.Border.hairline))
    }
}

// MARK: - Choosing

/// The two small chevrons at the right end of a popup.
struct PopupChevrons: View {
    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: 5, y: 6.5))
            path.addLine(to: CGPoint(x: 8, y: 3.5))
            path.addLine(to: CGPoint(x: 11, y: 6.5))
            path.move(to: CGPoint(x: 5, y: 9.5))
            path.addLine(to: CGPoint(x: 8, y: 12.5))
            path.addLine(to: CGPoint(x: 11, y: 9.5))
        }
        .stroke(DS.Color.dim, style: StrokeStyle(lineWidth: DS.Material.radioStroke, lineCap: .round, lineJoin: .round))
        .frame(width: DS.Control.iconSize, height: DS.Control.iconSize)
    }
}

/// The popup: the current choice in a control-fill button with chevrons, the options in a
/// menu under it. Drawn by the app, not AppKit, so it reads like the rest of the page.
struct PopupButton<Selection: Hashable>: View {
    @Binding var selection: Selection
    let options: [(Selection, String)]
    var width: CGFloat = DS.Control.popupWidth

    private var currentLabel: String {
        options.first { $0.0 == selection }?.1 ?? ""
    }

    var body: some View {
        Menu {
            Picker("", selection: $selection) {
                ForEach(options, id: \.0) { value, label in
                    Text(label).tag(value)
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        } label: {
            HStack(spacing: DS.Space.snug) {
                Text(currentLabel)
                    .font(DS.Font.body)
                    .foregroundStyle(DS.Color.ink)
                    .lineLimit(1)
                Spacer(minLength: 0)
                PopupChevrons()
            }
            .padding(.leading, DS.Control.padX)
            .padding(.trailing, DS.Control.padXQuiet)
            .frame(width: width, height: DS.Control.height)
            .background(DS.Color.controlFill, in: RoundedRectangle(cornerRadius: DS.Radius.control))
            .overlay(RoundedRectangle(cornerRadius: DS.Radius.control).strokeBorder(DS.Color.border, lineWidth: DS.Border.hairline))
            .contentShape(RoundedRectangle(cornerRadius: DS.Radius.control))
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .handCursor()
    }
}

/// A radio mark for a pick-one list: a ring, and a dot when chosen.
struct RadioMark: View {
    let isOn: Bool

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(isOn ? DS.Color.ink : DS.Color.radioOff, lineWidth: DS.Material.radioStroke)
            if isOn {
                Circle()
                    .fill(DS.Color.ink)
                    .frame(width: DS.Material.radioDot, height: DS.Material.radioDot)
            }
        }
        .frame(width: DS.Material.radioSize, height: DS.Material.radioSize)
    }
}

/// A tick box, white with a dark check when on.
struct TickBox: View {
    let isOn: Bool

    var body: some View {
        RoundedRectangle(cornerRadius: DS.Radius.chip)
            .fill(isOn ? DS.Color.ink : DS.Color.tickFill)
            .overlay {
                if isOn {
                    CarbonIcon(name: "checkmark", size: DS.Material.tickMark)
                        .foregroundStyle(DS.Color.inkOnInverted)
                } else {
                    RoundedRectangle(cornerRadius: DS.Radius.chip)
                        .strokeBorder(DS.Color.tickEdge, lineWidth: DS.Border.hairline)
                }
            }
            .frame(width: DS.Material.tickSize, height: DS.Material.tickSize)
    }
}

// MARK: - Status and instruments

/// The result of an action, where the action was: a green tick and a few words. Replaces
/// toasts. The caller shows it for `DS.Motion.statusHold`.
struct StatusLine: View {
    let text: String
    var icon: String = "checkmark"

    var body: some View {
        HStack(spacing: DS.Space.snug) {
            CarbonIcon(name: icon, size: DS.Control.iconSize - DS.Space.hair)
                .foregroundStyle(DS.Color.live)
            Text(text)
                .font(DS.Font.caption)
                .foregroundStyle(DS.Color.inkSecondary)
        }
        .frame(height: DS.Control.height)
    }
}

/// The glyph at the head of a floating panel's status row: a steady dot (live), a hollow
/// ring (paused), or a Carbon mark. Never animated.
struct StatusGlyph: View {
    enum Kind { case dot, paused, busy, done, warning }
    let kind: Kind

    var body: some View {
        Group {
            switch kind {
            case .dot:
                Circle().fill(DS.Color.ink)
                    .frame(width: DS.Control.statusDot, height: DS.Control.statusDot)
            case .paused:
                Circle().strokeBorder(DS.Color.inkSecondary, lineWidth: DS.Border.pausedRing)
                    .frame(width: DS.Control.statusDot, height: DS.Control.statusDot)
            case .busy: CarbonIcon(name: "circle-dash", size: DS.Control.statusGlyph)
            case .done: CarbonIcon(name: "checkmark", size: DS.Control.statusGlyph)
            case .warning: CarbonIcon(name: "warning", size: DS.Control.statusGlyph)
            }
        }
        .foregroundStyle(DS.Color.ink)
        .frame(width: DS.Control.statusGlyph, height: DS.Control.statusGlyph)
    }
}

/// A thin progress line with the percentage beside it.
struct ProgressLine: View {
    let fraction: Double

    var body: some View {
        let clamped = max(0, min(1, fraction))
        HStack(spacing: DS.Space.navInset) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: DS.Material.progressHeight / 2).fill(DS.Color.gaugeOff)
                RoundedRectangle(cornerRadius: DS.Material.progressHeight / 2)
                    .fill(DS.Color.ink)
                    .frame(width: DS.Material.progressWidth * CGFloat(clamped))
            }
            .frame(width: DS.Material.progressWidth, height: DS.Material.progressHeight)
            Text("\(Int((clamped * 100).rounded()))%")
                .font(DS.Font.data)
                .foregroundStyle(DS.Color.ink)
        }
    }
}

/// A 2 px line along the foot of a floating card that runs down as time passes: full when
/// the time starts, empty when it ends. Ink over the gauge track.
struct TimeLeftLine: View {
    /// 1 at the start, 0 at the end.
    let remaining: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Rectangle().fill(DS.Color.gaugeOff)
                Rectangle().fill(DS.Color.ink)
                    .frame(width: geo.size.width * CGFloat(max(0, min(1, remaining))))
            }
        }
        .frame(height: DS.Border.bar)
    }
}

/// Five blocks with a label.
struct GaugeLine: View {
    let label: String
    let value: Int

    var body: some View {
        HStack(spacing: DS.Space.navInset) {
            Text(label.uppercased())
                .font(DS.Font.micro)
                .tracking(DS.Font.microTracking)
                .foregroundStyle(DS.Color.dim)
                .frame(width: DS.Material.gaugeLabelWidth, alignment: .leading)
            HStack(spacing: DS.Material.gaugeBlockGap) {
                ForEach(0..<DS.Material.gaugeBlocks, id: \.self) { index in
                    Rectangle()
                        .fill(index < value ? DS.Color.ink : DS.Color.gaugeOff)
                        .frame(width: DS.Material.gaugeBlockWidth, height: DS.Material.gaugeBlockHeight)
                }
            }
        }
    }
}

/// A level meter: round dots that fill left to right in the one colour, damped so it rises
/// and drains smoothly. The damping lives in a plain reference type on purpose: it advances
/// inside the Canvas closure, and SwiftUI state changed during drawing is undefined behaviour.
struct LevelMeter: View {
    /// 0...1.
    let level: Float
    var isActive: Bool
    var segments = DS.Material.meterSegments

    @State private var movement = Damper()

    private final class Damper {
        var position: Double = 0
    }

    static func naturalWidth(segments: Int = DS.Material.meterSegments) -> CGFloat {
        CGFloat(segments) * (DS.Material.meterDotSize + DS.Material.meterSegmentGap) - DS.Material.meterSegmentGap
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { _ in
            Canvas { context, size in
                advance()
                let dot = DS.Material.meterDotSize
                let lit = Int((movement.position * Double(segments)).rounded())
                for index in 0..<segments {
                    let x = CGFloat(index) * (dot + DS.Material.meterSegmentGap)
                    let rect = CGRect(x: x, y: (size.height - dot) / 2, width: dot, height: dot)
                    context.fill(Path(ellipseIn: rect), with: .color(index < lit ? DS.Color.live : DS.Color.liveOff))
                }
            }
        }
        .frame(width: Self.naturalWidth(segments: segments), height: DS.Material.meterDotSize * 2)
    }

    private func advance() {
        let target = isActive ? Double(min(max(level, 0), 1)) : 0
        let time = target > movement.position ? DS.Motion.meterAttack : DS.Motion.meterRelease
        let step = 1.0 / 30.0 / time
        let delta = target - movement.position
        movement.position = min(max(movement.position + min(max(delta, -step), step), 0), 1)
    }
}
