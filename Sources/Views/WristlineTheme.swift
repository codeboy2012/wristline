import SwiftUI

/// The visual language used throughout Wristline: near-black surfaces, a single
/// signal-lime accent, rounded geometry and uppercase micro-labels above body copy.
enum Theme {
    enum Palette {
        /// The base canvas, almost black so the watch's OLED panel stays deep.
        static let background = Color(red: 8 / 255, green: 8 / 255, blue: 10 / 255)
        /// The default card and incoming bubble fill.
        static let surface = Color(red: 27 / 255, green: 27 / 255, blue: 32 / 255)
        /// A slightly lifted surface for controls and chips.
        static let surfaceRaised = Color(red: 42 / 255, green: 42 / 255, blue: 48 / 255)
        /// Hairline used to separate surfaces from the canvas.
        static let stroke = Color.white.opacity(0.08)
        /// The one accent: a signal lime that reads well on OLED.
        static let accent = Color(red: 198 / 255, green: 255 / 255, blue: 62 / 255)
        /// Text drawn on top of the accent.
        static let onAccent = Color(red: 10 / 255, green: 14 / 255, blue: 2 / 255)
        static let secondaryText = Color.white.opacity(0.58)
        static let tertiaryText = Color.white.opacity(0.38)
        static let danger = Color(red: 255 / 255, green: 96 / 255, blue: 96 / 255)
    }

    enum Fonts {
        static let display = Font.system(size: 22, weight: .bold, design: .rounded)
        static let title = Font.system(size: 15, weight: .semibold, design: .rounded)
        static let body = Font.system(size: 15, weight: .regular, design: .rounded)
        static let micro = Font.system(size: 11, weight: .medium, design: .rounded)
        static let label = Font.system(size: 9, weight: .heavy, design: .rounded)
    }

    enum Metrics {
        static let cardRadius: CGFloat = 14
        static let bubbleRadius: CGFloat = 16
        static let gutter: CGFloat = 6
    }
}

extension View {
    /// Fills the screen with the Wristline canvas and a faint accent glow at the top.
    func wristlineBackground() -> some View {
        background {
            ZStack {
                Theme.Palette.background
                RadialGradient(colors: [Theme.Palette.accent.opacity(0.10), .clear],
                               center: .top,
                               startRadius: 0,
                               endRadius: 240)
            }
            .ignoresSafeArea()
        }
    }
}

/// Small uppercase, letter-spaced text used above or instead of larger labels.
struct MicroLabel: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text.uppercased())
            .font(Theme.Fonts.label)
            .tracking(1.2)
            .foregroundStyle(Theme.Palette.tertiaryText)
    }
}

/// The Wristline mark: a five-bar signal drawn in the accent colour.
struct SignalMark: View {
    private let barHeights: [CGFloat] = [7, 14, 20, 12, 6]

    var body: some View {
        HStack(alignment: .center, spacing: 3) {
            ForEach(Array(barHeights.enumerated()), id: \.offset) { _, height in
                Capsule()
                    .fill(Theme.Palette.accent)
                    .frame(width: 3, height: height)
            }
        }
        .frame(height: 20)
        .accessibilityHidden(true)
    }
}

/// A capsule button in the accent colour, a quiet surface variant or a danger variant.
struct SignalButtonStyle: ButtonStyle {
    enum Role {
        case primary, quiet, destructive
    }

    var role: Role = .primary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.Fonts.title)
            .foregroundStyle(foregroundColor)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .background(backgroundColor, in: Capsule())
            .overlay(Capsule().strokeBorder(strokeColor, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.75 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }

    private var foregroundColor: Color {
        switch role {
        case .primary: return Theme.Palette.onAccent
        case .quiet: return .primary
        case .destructive: return Theme.Palette.danger
        }
    }

    private var backgroundColor: Color {
        switch role {
        case .primary: return Theme.Palette.accent
        case .quiet: return Theme.Palette.surface
        case .destructive: return Theme.Palette.surface
        }
    }

    private var strokeColor: Color {
        switch role {
        case .primary: return .clear
        case .quiet, .destructive: return Theme.Palette.stroke
        }
    }
}
