import SwiftUI

/// Null Mode design tokens — "chrome millionaire": graphite black with a
/// single 7-stop silver gradient reserved for the key element on screen
/// (primary button, logo/wordmark, countdown ring). Everything else stays
/// in blacks with thin 1px borders.
///
/// These values are shared 1:1 with the iPhone app. Do not add colors here
/// without updating both apps.
enum Theme {
    // MARK: - Tokens

    static let background = Color(hex: 0x08090B)
    static let surface = Color(hex: 0x111315)
    static let border = Color(hex: 0x2B2E32)
    static let foreground = Color(hex: 0xF0F2F4)
    static let textMuted = Color(hex: 0xA0A5AB)
    static let silver = Color(hex: 0xBEC5CC)
    static let steel = Color(hex: 0x77818C)
    static let danger = Color(hex: 0xF4514F)

    // MARK: - Chrome

    static let chromeStops: [Color] = [
        Color(hex: 0xFBFCFE),
        Color(hex: 0xAEB7C6),
        Color(hex: 0xF1F4F9),
        Color(hex: 0x7D889B),
        Color(hex: 0xE6EAF1),
        Color(hex: 0x9AA4B5),
        Color(hex: 0xF8FAFC),
    ]

    /// The chrome gradient. Use ONLY on the key element of a screen.
    static let chrome = LinearGradient(
        colors: chromeStops,
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    // MARK: - Shape

    static let radius: CGFloat = 10
    static let hairline: CGFloat = 1

    // MARK: - Type

    /// Primary UI face — SF Pro.
    static func sans(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        Font.system(size: size, weight: weight, design: .default)
    }

    /// Monospaced face — reserved for the countdown and domain names.
    static func mono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        Font.system(size: size, weight: weight, design: .monospaced)
    }

    static let caption = sans(11, weight: .medium)
    static let body = sans(13)
    static let bodyStrong = sans(13, weight: .semibold)
    static let domain = mono(12, weight: .medium)
}

extension Color {
    init(hex: UInt32) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: 1
        )
    }
}

// MARK: - Shared components

/// Surface card with a 1px border.
struct CardBackground: ViewModifier {
    var stroke: Color = Theme.border
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: Theme.radius, style: .continuous)
                    .fill(Theme.surface)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.radius, style: .continuous)
                    .stroke(stroke, lineWidth: Theme.hairline)
            )
    }
}

extension View {
    func card(stroke: Color = Theme.border) -> some View {
        modifier(CardBackground(stroke: stroke))
    }
}

/// The ∅ mark: a circle crossed by a single diagonal.
struct NullGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let r = side / 2
        let c = CGPoint(x: rect.midX, y: rect.midY)
        var p = Path()
        p.addEllipse(in: CGRect(x: c.x - r, y: c.y - r, width: side, height: side))
        // Diagonal extends ~18% past the circle, bottom-left → top-right.
        let d = (r * 1.18) / 2.0.squareRoot()
        p.move(to: CGPoint(x: c.x - d, y: c.y + d))
        p.addLine(to: CGPoint(x: c.x + d, y: c.y - d))
        return p
    }
}

/// Chrome ∅ logo.
struct NullLogo: View {
    var size: CGFloat = 28
    var body: some View {
        NullGlyph()
            .stroke(Theme.chrome, style: StrokeStyle(lineWidth: max(1.5, size * 0.09), lineCap: .round))
            .frame(width: size * 0.8, height: size * 0.8)
            .frame(width: size, height: size)
            .accessibilityLabel("Null Mode")
    }
}

/// "NULL MODE" wordmark in chrome.
struct Wordmark: View {
    var size: CGFloat = 15
    var body: some View {
        Text("NULL MODE")
            .font(Theme.sans(size, weight: .heavy))
            .tracking(size * 0.28)
            .foregroundStyle(Theme.chrome)
            .fixedSize()
    }
}

/// Small uppercase section label followed by a hairline rule.
struct SectionHeader: View {
    let title: String
    var body: some View {
        HStack(spacing: 10) {
            Text(title.uppercased())
                .font(Theme.caption)
                .tracking(1.4)
                .foregroundColor(Theme.textMuted)
                .fixedSize()
            Rectangle()
                .fill(Theme.border)
                .frame(height: Theme.hairline)
        }
    }
}

/// Primary call-to-action: dark text on chrome. Falls back to an inert
/// surface look when disabled so chrome is never shown on a dead button.
struct ChromeButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.sans(14, weight: .semibold))
            .foregroundColor(isEnabled ? Theme.background : Theme.steel)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 13)
            .background(
                RoundedRectangle(cornerRadius: Theme.radius, style: .continuous)
                    .fill(isEnabled ? AnyShapeStyle(Theme.chrome) : AnyShapeStyle(Theme.surface))
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.radius, style: .continuous)
                    .stroke(isEnabled ? Color.white.opacity(0.35) : Theme.border, lineWidth: Theme.hairline)
            )
            .opacity(configuration.isPressed ? 0.85 : 1)
            .contentShape(Rectangle())
    }
}

/// Secondary button: transparent with a 1px border.
struct OutlineButtonStyle: ButtonStyle {
    var tint: Color = Theme.foreground
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.sans(12, weight: .semibold))
            .foregroundColor(isEnabled ? tint : Theme.steel)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(configuration.isPressed ? Theme.border : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(isEnabled ? tint.opacity(0.5) : Theme.border, lineWidth: Theme.hairline)
            )
            .contentShape(Rectangle())
    }
}

/// Pulsing status dot.
struct PulseDot: View {
    var color: Color = Theme.danger
    @State private var on = true
    var body: some View {
        Circle()
            .fill(color)
            .frame(width: 7, height: 7)
            .opacity(on ? 1 : 0.35)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.9).repeatForever()) {
                    on.toggle()
                }
            }
    }
}
