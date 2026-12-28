import SwiftUI

/// The design system, taken from SigmaFlow. Geist as the foundation, a native Mac frame.
/// Vercel's dark gray scale is the whole palette. Geist Pixel is the only text face; Geist
/// Mono carries code-like strings. Dark only. Radius 8 on cards, 6 on controls. Nothing blinks.
///
/// Every colour, size, radius and duration a view needs is a token here. Views must not
/// contain literal values; if a number is missing, add the token.
enum DS {

    // MARK: - Color

    enum Color {
        // Geist dark scale, read from the stylesheet vercel.com ships.
        static let bg100 = swatch(0x0A0A0A)
        static let bg200 = swatch(0x000000)
        static let gray100 = swatch(0x1A1A1A)
        static let gray200 = swatch(0x1F1F1F)
        static let gray300 = swatch(0x292929)
        static let gray400 = swatch(0x2E2E2E)
        static let gray500 = swatch(0x454545)
        static let gray600 = swatch(0x878787)
        static let gray700 = swatch(0x8F8F8F)
        static let gray800 = swatch(0x7D7D7D)
        static let gray900 = swatch(0xA1A1A1)
        static let gray1000 = swatch(0xEDEDED)
        /// Where macOS itself would put blue: a toggle's on state, a focus ring.
        static let blue700 = swatch(0x0071F6)

        /// Every 1 px edge.
        static let border = SwiftUI.Color.white.opacity(0.145)
        /// A stronger edge: the focused field, the hovered button, a floating panel.
        static let borderStrong = SwiftUI.Color.white.opacity(0.20)
        /// Control fill: buttons, popups, fields, key chips.
        static let controlFill = SwiftUI.Color.white.opacity(0.06)
        /// Hover on anything clickable.
        static let hoverFill = SwiftUI.Color.white.opacity(0.08)
        /// The selected sidebar row, a hovered path part, a button held down.
        static let selectedFill = SwiftUI.Color.white.opacity(0.10)
        /// The inverted button held down: a step darker than its hover.
        static let invertedPressed = gray600
        /// The edge of the timer card while it is lit as one Clear target (time is up, pointer on it).
        static let litEdge = SwiftUI.Color.white.opacity(0.32)
        /// The ruler's ghost mark: where a press would put the length.
        static let ghostMark = SwiftUI.Color.white.opacity(0.40)

        /// Card surface over the background.
        static let glass = SwiftUI.Color(.sRGB, red: 10/255, green: 10/255, blue: 10/255, opacity: 0.72)
        /// Sidebar over the background (vibrancy in code, this colour laid over it).
        static let rail = SwiftUI.Color.black.opacity(0.55)
        /// A floating panel: real glass, with a blur behind it.
        static let floatingGlass = SwiftUI.Color(.sRGB, red: 16/255, green: 16/255, blue: 16/255, opacity: 0.62)
        /// A recessed footer inside a card.
        static let footer = SwiftUI.Color.black.opacity(0.35)
        /// The editor row at the head of a list card: a shade lighter than the card.
        static let editorFill = SwiftUI.Color.white.opacity(0.03)
        /// An unlit gauge block, and the track of a progress or countdown line.
        static let gaugeOff = SwiftUI.Color.white.opacity(0.14)
        /// The ring of a radio mark that is not chosen.
        static let radioOff = SwiftUI.Color.white.opacity(0.35)
        /// Laid over the blue glass background. Light, because the glass card over it already
        /// darkens it; together they keep the blue visible and the ink readable.
        static let backgroundScrim = SwiftUI.Color.black.opacity(0.20)
        /// Over the page while a question (delete?) is open, and the question's own card.
        static let questionVeil = SwiftUI.Color.black.opacity(0.55)
        static let questionFill = swatch(0x111111)
        /// The tick box: its edge while empty, its fill.
        static let tickEdge = SwiftUI.Color.white.opacity(0.45)
        static let tickFill = SwiftUI.Color.black.opacity(0.35)

        // Text
        static let ink = gray1000
        static let inkSecondary = gray900
        static let dim = gray700
        static let placeholder = gray600
        /// Label on the inverted button.
        static let inkOnInverted = bg100

        /// The one colour: a live signal (a level meter, a done tick).
        static let live = swatch(0x32D74B)
        static let liveOff = SwiftUI.Color.white.opacity(0.18)

        private static func swatch(_ hex: UInt32) -> SwiftUI.Color {
            SwiftUI.Color(
                .sRGB,
                red: Double((hex >> 16) & 0xFF) / 255,
                green: Double((hex >> 8) & 0xFF) / 255,
                blue: Double(hex & 0xFF) / 255
            )
        }
    }

    // MARK: - Material

    enum Material {
        /// How far a scrolled list fades out at an edge that has more beyond it.
        static let scrollFade: CGFloat = 40
        /// The sidebar column.
        static let sidebarWidth: CGFloat = 220
        /// The main window: opens at this size, never shrinks below the minimum.
        static let windowWidth: CGFloat = 1160
        static let windowHeight: CGFloat = 760
        static let windowMinWidth: CGFloat = 980
        static let windowMinHeight: CGFloat = 620
        /// Room for the traffic lights at the top of the sidebar.
        static let titleBarClearance: CGFloat = 52
        /// A sidebar item.
        static let navRowHeight: CGFloat = 38
        /// The search box at the head of a list page.
        static let searchWidth: CGFloat = 360
        /// A row inside a card, without a caption.
        static let cardRowHeight: CGFloat = 52
        /// The underline under the open tab.
        static let tabUnderline: CGFloat = 2
        /// A radio mark and its dot.
        static let radioSize: CGFloat = 16
        static let radioDot: CGFloat = 8
        static let radioStroke: CGFloat = 1.5
        /// A progress line.
        static let progressWidth: CGFloat = 92
        static let progressHeight: CGFloat = 2
        /// Five-block gauges.
        static let gaugeBlocks: Int = 5
        static let gaugeBlockWidth: CGFloat = 14
        static let gaugeBlockHeight: CGFloat = 4
        static let gaugeBlockGap: CGFloat = 3
        static let gaugeLabelWidth: CGFloat = 68
        /// The tick box.
        static let tickSize: CGFloat = 16
        static let tickMark: CGFloat = 12
        /// Faint actions at the end of a list (delete, the path bar).
        static let faintOpacity: Double = 0.75
        /// The app icon beside the wordmark.
        static let logoSize: CGFloat = 28
        /// A floating panel: its width, where a passing one sits above the Dock, and how far a
        /// lasting one sits in from the screen's corner.
        static let floatingWidth: CGFloat = 440
        static let floatingBottomInset: CGFloat = 96
        static let floatingCornerInset: CGFloat = 14
        /// The delete question.
        static let questionWidth: CGFloat = 360
        static let questionPad: CGFloat = 20

        // Level meter: round dots that fill left to right.
        static let meterSegments: Int = 14
        static let meterSegmentGap: CGFloat = 3
        static let meterDotSize: CGFloat = 5

        // Sigma Timer.
        /// The menu bar window's width.
        static let timerWidth: CGFloat = 300
        /// The floating widget: never narrower than this, its X on hover, and how far the
        /// pointer moves before a press becomes a drag (so a click stays a click).
        static let widgetMinWidth: CGFloat = 168
        static let widgetCloseSize: CGFloat = 20
        static let dragSlop: CGFloat = 2
        /// The settings window: this wide, as tall as its groups.
        static let settingsWidth: CGFloat = 440
        /// Room for the traffic lights above a window that has no sidebar.
        static let settingsTopClearance: CGFloat = 28
        /// The menu bar glyph.
        static let menuBarIcon: CGFloat = 16
        /// The volume slider's knob.
        static let sliderThumb: CGFloat = 14
        /// The ruler in the menu bar window: one tick a minute, the mark where the length is.
        static let rulerHeight: CGFloat = 36
        static let rulerTick: CGFloat = 1
        static let rulerMark: CGFloat = 2
        /// The menu bar window's time, at the foot.
        static let menuBarWindowPadY: CGFloat = 18
        /// A preset's number between its minus and plus.
        static let stepperValueWidth: CGFloat = 52
    }

    // MARK: - Controls

    /// Geist's form sizes: 32 for a control, 36 for a prominent one, 40 for a hero.
    enum Control {
        static let height: CGFloat = 32
        static let heightProminent: CGFloat = 36
        static let heightHero: CGFloat = 40
        static let padX: CGFloat = 12
        /// A quiet (tertiary) button sits a little tighter.
        static let padXQuiet: CGFloat = 10
        /// A compact button, for a floating panel's row of several.
        static let heightCompact: CGFloat = 26
        static let padXCompact: CGFloat = 8
        static let iconGapCompact: CGFloat = 6
        static let iconSize: CGFloat = 16
        /// Sidebar item icons sit a touch smaller than button icons.
        static let navIconSize: CGFloat = 15
        static let iconGap: CGFloat = 8
        static let fieldHeight: CGFloat = 32
        static let fieldPadX: CGFloat = 12
        static let fieldPadY: CGFloat = 8
        /// A multi-line input never starts shorter than this.
        static let fieldMinHeight: CGFloat = 64
        /// A popup in a card row; the wide one holds a long label.
        static let popupWidth: CGFloat = 200
        static let popupWidthWide: CGFloat = 240
        static let iconSizeSmall: CGFloat = 14
        static let iconSizeTiny: CGFloat = 12
        /// The control lane at the right edge of a card row is at least this wide.
        static let laneMinWidth: CGFloat = 32
        /// The glyph at the head of a floating panel's status row, and its dot.
        static let statusGlyph: CGFloat = 12
        static let statusDot: CGFloat = 8
        /// The dot beside a sidebar item while something there is live.
        static let liveDot: CGFloat = 6
    }

    // MARK: - Type

    /// Geist Pixel is the only text face. The Square shape is the base; the Circle shape is
    /// a texture accent used in one place only, the second half of the wordmark. Geist Mono
    /// carries code-like strings: paths, commands. All ship in Resources/Fonts under the OFL
    /// and register through ATSApplicationFontsPath.
    ///
    /// Pixel has a single weight, so emphasis reads through ink, never through weight.
    enum Font {
        private static let pixel = "GeistPixel-Square"
        private static let pixelAccent = "GeistPixel-Circle"
        private static let monoFace = "GeistMono-Regular"

        /// A page title.
        static let title = pixelFont(22)
        /// The app's name in the sidebar head, and its accent half.
        static let wordmark = pixelFont(28)
        static let wordmarkAccent = SwiftUI.Font.custom(pixelAccent, size: 28)
        /// Section labels, uppercase through `Eyebrow`.
        static let eyebrow = pixelFont(12)
        static let eyebrowTracking: CGFloat = 0.72
        /// Rows, controls, buttons.
        static let body = pixelFont(14)
        /// One line under a row, in secondary ink.
        static let caption = pixelFont(13)
        /// File names, counts, timers.
        static let data = pixelFont(13).monospacedDigit()
        /// Words a person reads at length: a list row's text, a floating panel's message.
        static let reading = pixelFont(15)
        /// A tile's name.
        static let tileTitle = pixelFont(20)
        /// Gauge labels, uppercase at the call site.
        static let micro = pixelFont(11)
        static let microTracking: CGFloat = 0.44
        /// A large readout, and the one big number a screen exists to show.
        static let readoutLarge = pixelFont(22).monospacedDigit()
        static let display = pixelFont(40).monospacedDigit()
        /// The one sentence at the head of a card of figures.
        static let sentence = pixelFont(18)
        /// A setup window's step title.
        static let stepTitle = pixelFont(26)
        /// Commands and paths, and the small counter inside a text box.
        static let mono = SwiftUI.Font.custom(monoFace, size: 12)
        static let monoSmall = SwiftUI.Font.custom(monoFace, size: 11)

        private static func pixelFont(_ size: CGFloat) -> SwiftUI.Font {
            .custom(pixel, size: size)
        }
    }

    // MARK: - Spacing

    enum Space {
        static let hair: CGFloat = 2
        static let tight: CGFloat = 4
        static let snug: CGFloat = 8
        static let base: CGFloat = 12
        static let roomy: CGFloat = 16
        static let wide: CGFloat = 24
        static let panel: CGFloat = 32
        static let section: CGFloat = 56
        /// Page content: 24 at the top, 28 at the sides and the foot.
        static let pageTop: CGFloat = 24
        static let pageSide: CGFloat = 28
        static let pageBottom: CGFloat = pageSide
        /// Between one section (eyebrow plus card) and the next.
        static let sectionGap: CGFloat = 28
        /// Eyebrow to its card.
        static let eyebrowGap: CGFloat = 8
        /// Inside a card row.
        static let rowPadX: CGFloat = 16
        static let rowPadY: CGFloat = 12
        /// Between label and caption in a row.
        static let captionGap: CGFloat = 2
        /// Prose never runs wider than this.
        static let measure: CGFloat = 620
        /// Sidebar list inset, and the gap between items.
        static let navInset: CGFloat = 10
        static let navGap: CGFloat = 8
        /// Inside a sidebar item: side inset, and icon to label.
        static let navItemPadX: CGFloat = 12
        static let navItemGap: CGFloat = 12
        /// The wordmark block: 6 above, 20 below, 20 at the sides; icon to name.
        static let wordmarkTop: CGFloat = 6
        static let wordmarkBottom: CGFloat = 20
        static let wordmarkSide: CGFloat = 20
        static let wordmarkLogoGap: CGFloat = 10
        /// The version line at the foot of the sidebar.
        static let versionPadY: CGFloat = 14
        /// Title to subtitle in a page header; the subtitle wraps at about 65 characters.
        static let headerGap: CGFloat = 8
        static let subtitleMeasure: CGFloat = 560
        /// Tabs in a strip, and a tab label to its underline.
        static let tabGap: CGFloat = 24
        static let tabLabelGap: CGFloat = 10
        /// Inside a tile, and between tiles.
        static let tilePad: CGFloat = 20
        static let tileGap: CGFloat = 16
        /// The editor row at the head of a list card.
        static let editorPad: CGFloat = 16
        static let editorGap: CGFloat = 12
        /// Eyebrow to the field under it.
        static let fieldLabelGap: CGFloat = 6
        /// The empty state inside a card: 48 above and below.
        static let emptyPadY: CGFloat = 48
        /// A day label above its rows: 12 above, 8 below.
        static let dayLabelTop: CGFloat = 12
        static let dayLabelBottom: CGFloat = 8
        /// A floating panel's inset: 18 across, 14 down.
        static let floatingPadX: CGFloat = 18
        static let floatingPadY: CGFloat = 14
    }

    // MARK: - Radius

    /// Geist: 6 on controls, 8 on cards. The window and floating panels are a little rounder.
    enum Radius {
        static let none: CGFloat = 0
        static let chip: CGFloat = 4
        static let control: CGFloat = 6
        static let card: CGFloat = 8
        static let window: CGFloat = 11
        static let floating: CGFloat = 12
        /// The app icon's corners as a share of its width, the Dock's proportion.
        static let appIconCorner: CGFloat = 0.225
    }

    // MARK: - Border

    enum Border {
        static let hairline: CGFloat = 1
        /// The hollow dot of something paused.
        static let pausedRing: CGFloat = 1.5
        /// Controls that can't act yet.
        static let disabledOpacity: Double = 0.35
        /// A line that fills or drains (a countdown, a notice's time left).
        static let bar: CGFloat = 2
        /// The dashed edge of a place to drop a file.
        static let dropDash: [CGFloat] = [4, 3]
    }

    // MARK: - Elevation

    enum Shadow {
        /// Under a floating panel, as drawn. The window server draws it, shaped to the card,
        /// so no view applies this directly.
        static let floating = Spec(color: .black.opacity(0.55), radius: 32, x: 0, y: 12)
        static let window = Spec(color: .black.opacity(0.45), radius: 24, x: 0, y: 10)

        struct Spec {
            let color: SwiftUI.Color
            let radius: CGFloat
            let x: CGFloat
            let y: CGFloat
        }
    }

    // MARK: - Motion

    /// Quick and quiet. Nothing blinks, nothing bounces.
    enum Motion {
        static let press = Animation.easeOut(duration: 0.05)
        static let release = Animation.easeOut(duration: 0.08)
        static let panel = Animation.easeInOut(duration: 0.15)
        static let fade = Animation.easeOut(duration: 0.22)
        /// A list scrolling to follow something.
        static let follow = Animation.easeInOut(duration: 0.35)
        /// A floating panel arriving and leaving.
        static let fadeIn: TimeInterval = 0.16
        static let fadeOut: TimeInterval = 0.3
        /// How long a status line ("Copied") stays before it fades.
        static let statusHold: TimeInterval = 1.5
        /// Deleting: how long Delete stays dim after the question opens, and how long Undo is offered.
        static let deleteArm: TimeInterval = 0.5
        static let undoHold: TimeInterval = 6
        /// Typing in a search box: exact matches at once, slower work after this pause.
        static let searchPause: TimeInterval = 0.25
        /// A floating panel growing: the window glides up on this ease-out.
        static let grow: TimeInterval = 0.26
        static let growCurve: (Float, Float, Float, Float) = (0.22, 1, 0.36, 1)
        /// The level meter rising and draining.
        static let meterAttack: TimeInterval = 0.12
        static let meterRelease: TimeInterval = 0.30
        /// How often a running timer reads the clock.
        static let tick: TimeInterval = 0.2
        /// Between rings, when the sound keeps going until it is stopped.
        static let ringGap: TimeInterval = 2
    }
}
