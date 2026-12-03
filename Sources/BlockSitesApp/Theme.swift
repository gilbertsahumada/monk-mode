import SwiftUI

/// Null Mode v2 — "chrome millionaire" materials: graphite black, brushed
/// steel, polished chrome and satin titanium.
///
/// Mirrors `NullMode/Theme.swift` in the iPhone app 1:1 (same tokens, same
/// gradients). The only platform difference: on macOS the metal highlights
/// follow the pointer instead of the gyroscope (see `MetalLight`).
enum Theme {
    // MARK: - Tokens

    static let background = Color(hex: 0x08090B)
    static let surface = Color(hex: 0x0E1012)
    static let surfaceRaised = Color(hex: 0x111315)
    static let tile = Color(hex: 0x1A1D21)
    static let border = Color(hex: 0x22252A)
    static let borderStrong = Color(hex: 0x2B2E32)
    static let foreground = Color(hex: 0xF0F2F4)
    static let textSecondary = Color(hex: 0xA0A5AB)
    static let textTertiary = Color(hex: 0x77818C)
    static let silver = Color(hex: 0xBEC5CC)
    static let ink = Color(hex: 0x0B0D10)
    static let engraved = Color(hex: 0x232831)
    static let danger = Color(hex: 0xF4514F)
    /// Light text on dark chips / pills.
    static let mist = Color(hex: 0xD5DAE1)

    // MARK: - Materials

    /// Polished chrome: a dark horizon reflected at mid-height.
    static let chromeHorizon = LinearGradient(stops: [
        .init(color: Color(hex: 0xFFFFFF), location: 0),
        .init(color: Color(hex: 0xE9EDF3), location: 0.40),
        .init(color: Color(hex: 0x8A94A6), location: 0.50),
        .init(color: Color(hex: 0x454C59), location: 0.53),
        .init(color: Color(hex: 0xB9C2D0), location: 0.72),
        .init(color: Color(hex: 0xFFFFFF), location: 1),
    ], startPoint: .top, endPoint: .bottom)

    /// Satin titanium (buttons and toggles).
    static let titanium = LinearGradient(stops: [
        .init(color: Color(hex: 0xFBFCFE), location: 0),
        .init(color: Color(hex: 0xDDE2E9), location: 0.45),
        .init(color: Color(hex: 0x9AA4B5), location: 0.50),
        .init(color: Color(hex: 0xC9D1DC), location: 0.75),
        .init(color: Color(hex: 0xF4F6F9), location: 1),
    ], startPoint: .top, endPoint: .bottom)

    static let titaniumSoft = LinearGradient(stops: [
        .init(color: Color(hex: 0xFBFCFE), location: 0),
        .init(color: Color(hex: 0xDDE2E9), location: 0.45),
        .init(color: Color(hex: 0xAEB7C6), location: 0.52),
        .init(color: Color(hex: 0xE6EAF1), location: 1),
    ], startPoint: .top, endPoint: .bottom)

    /// Brushed steel colors (angular gradient of the disc).
    static let brushedStops: [Color] = [
        0xF4F6F9, 0x8B95A6, 0xE8ECF1, 0x5E6878, 0xD9DEE6, 0xA3ACBB,
        0xF8FAFC, 0x6E7889, 0xE1E6EC, 0x9AA4B5, 0xF4F6F9,
    ].map { Color(hex: $0) }

    /// Chrome progress ring.
    static let ringChrome = AngularGradient(
        colors: [Color(hex: 0xF8FAFC), Color(hex: 0xAEB7C6), Color(hex: 0xF1F4F9)],
        center: .center
    )

    /// "Live" green: the ring and halo while a lockdown runs.
    static let liveGreen = Color(hex: 0x5BBD74)
    static let liveRing = LinearGradient(
        colors: [Color(hex: 0xA7E8B8), Color(hex: 0x5BBD74), Color(hex: 0x8FDCA3)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    // MARK: - Type

    static let wordmark = Font.system(size: 15, weight: .bold).width(.expanded)

    /// SF Pro Expanded — headlines and the engraved countdown.
    static func display(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight).width(.expanded)
    }

    /// Monospaced face — reserved for domain names.
    static func mono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }

    static let domain = mono(12, weight: .medium)

    // MARK: - Shape

    /// Corner rule: controls are capsules; containers use this continuous radius
    /// (compact desktop density, v8).
    static let containerRadius: CGFloat = 12
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: 1)
    }
}

// MARK: - Light that follows the pointer

/// Where the "light" sits, in -1…1 on each axis relative to the window
/// centre. The iPhone app feeds this from the gyroscope; on the Mac the
/// root view feeds it from the pointer (`trackMetalLight()`).
@MainActor
final class MetalLight: ObservableObject {
    @Published var tilt: CGPoint = .zero
}

extension View {
    /// Installs a `MetalLight` driven by the pointer position over this view.
    func trackMetalLight(_ light: MetalLight) -> some View {
        GeometryReader { geo in
            self
                .frame(width: geo.size.width, height: geo.size.height)
                .onContinuousHover(coordinateSpace: .local) { phase in
                    switch phase {
                    case .active(let p):
                        let w = max(geo.size.width, 1), h = max(geo.size.height, 1)
                        let x = min(1, max(-1, (p.x / w) * 2 - 1))
                        let y = min(1, max(-1, (p.y / h) * 2 - 1))
                        withAnimation(.easeOut(duration: 0.25)) {
                            light.tilt = CGPoint(x: x * 0.6, y: y * 0.6)
                        }
                    case .ended:
                        withAnimation(.easeOut(duration: 0.8)) { light.tilt = .zero }
                    }
                }
        }
        .environmentObject(light)
    }
}

// MARK: - Materials

/// Brushed steel disc (like a watch dial) with a moving highlight.
struct BrushedDisc<Content: View>: View {
    var size: CGFloat
    @ViewBuilder var content: Content
    @EnvironmentObject private var light: MetalLight

    var body: some View {
        ZStack {
            TimelineView(.animation(minimumInterval: 1.0 / 30)) { context in
                let t = context.date.timeIntervalSinceReferenceDate
                let angle = 210 + light.tilt.x * 90 + light.tilt.y * 45 + t.truncatingRemainder(dividingBy: 60) * 6
                let hx = 0.32 + light.tilt.x * 0.25, hy = 0.24 + light.tilt.y * 0.2
                ZStack {
                    AngularGradient(colors: Theme.brushedStops, center: .center, angle: .degrees(angle))
                    RadialGradient(colors: [.white.opacity(0.85), .white.opacity(0)],
                                   center: UnitPoint(x: hx, y: hy), startRadius: 0, endRadius: size * 0.36)
                }
            }
            // Concentric brush lines are static: drawn once, outside the timeline.
            BrushLines()
                .drawingGroup()
        }
        .clipShape(Circle())
        .overlay(Circle().strokeBorder(LinearGradient(colors: [.white.opacity(0.9), .black.opacity(0.45)],
                                                      startPoint: .top, endPoint: .bottom), lineWidth: 1.5))
        .frame(width: size, height: size)
        .overlay { content }
        .shadow(color: Theme.silver.opacity(0.14), radius: size * 0.09, y: size * 0.09)
    }
}

private struct BrushLines: View {
    var body: some View {
        Canvas { ctx, sz in
            let c = CGPoint(x: sz.width / 2, y: sz.height / 2)
            var r: CGFloat = 1
            var lightLine = true
            while r < sz.width / 2 {
                let path = Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2))
                ctx.stroke(path, with: .color(lightLine ? .white.opacity(0.07) : .black.opacity(0.06)), lineWidth: 1)
                r += 1.5
                lightLine.toggle()
            }
        }
    }
}

extension View {
    /// Text engraved into metal (dark with a bright lower edge).
    func engraved() -> some View {
        foregroundStyle(Theme.engraved)
            .shadow(color: .white.opacity(0.75), radius: 0, y: 1)
    }

    /// Text in polished chrome.
    func chrome() -> some View {
        foregroundStyle(Theme.chromeHorizon)
    }
}

/// Satin titanium surface with top highlight, bottom shade and a sheen
/// that sweeps across it.
struct TitaniumSurface: View {
    var animated: Bool = true
    @State private var sweep = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Theme.titanium
                if animated {
                    LinearGradient(colors: [.white.opacity(0), .white.opacity(0.75), .white.opacity(0)],
                                   startPoint: .leading, endPoint: .trailing)
                        .frame(width: geo.size.width * 0.4)
                        .rotationEffect(.degrees(20))
                        .offset(x: sweep ? geo.size.width * 1.1 : -geo.size.width * 1.1)
                }
            }
            .overlay(alignment: .top) { Rectangle().fill(.white).frame(height: 1) }
            .overlay(alignment: .bottom) {
                LinearGradient(colors: [.clear, .black.opacity(0.3)], startPoint: .top, endPoint: .bottom).frame(height: 4)
            }
        }
        .onAppear {
            guard animated else { return }
            withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: false)) { sweep = true }
        }
    }
}

/// Titanium capsule button.
struct TitaniumButtonStyle: ButtonStyle {
    var height: CGFloat = 32

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold))
            .padding(.horizontal, 16)
            .foregroundStyle(Theme.ink)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(TitaniumSurface())
            .clipShape(Capsule())
            .overlay(Capsule().stroke(.black, lineWidth: 1))
            .shadow(color: Theme.silver.opacity(0.14), radius: 5, y: 6)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// Secondary button: transparent capsule with a 1px border.
struct OutlineButtonStyle: ButtonStyle {
    var tint: Color = Theme.mist
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(isEnabled ? tint : Theme.textTertiary)
            .padding(.horizontal, 12)
            .frame(height: 28)
            .background(Capsule().fill(configuration.isPressed ? Theme.borderStrong : Color.clear))
            .overlay(Capsule().stroke(isEnabled ? tint.opacity(0.5) : Theme.borderStrong, lineWidth: 1))
            .contentShape(Capsule())
    }
}

/// Dark container with a thin border.
struct Panel<Content: View>: View {
    var padding: CGFloat = 16
    var stroke: Color = Theme.border
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.containerRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Theme.containerRadius, style: .continuous).stroke(stroke))
    }
}

/// Section label: sentence case, 13 pt semibold, secondary color (v8: no
/// all-caps text outside the wordmark).
struct SectionLabel: View {
    let text: String
    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Theme.textSecondary)
            .accessibilityAddTraits(.isHeader)
    }
}

/// A state as a bare icon plus a short word ("Estricto", "Hasta 18:40",
/// "4 sitios"). No tile or border behind the icon.
struct MetaLabel: View {
    let symbol: String
    let text: String
    var color: Color = Theme.textSecondary

    init(_ symbol: String, _ text: String, color: Color = Theme.textSecondary) {
        self.symbol = symbol
        self.text = text
        self.color = color
    }

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .medium))
                .frame(width: 13)
            Text(text)
                .font(.system(size: 12))
                .lineLimit(1)
        }
        .foregroundStyle(color)
        .fixedSize()
        .accessibilityElement(children: .combine)
    }
}

/// Bare 26-pt slot for a row icon (no background, no border).
struct IconSlot<Content: View>: View {
    var size: CGFloat = 26
    @ViewBuilder var content: Content
    var body: some View {
        content.frame(width: size, height: size)
    }
}

/// The ∅ mark: a circle crossed by a single diagonal. Same geometry as the
/// iPhone app.
struct NullGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let inset = rect.width * 0.2
        p.addEllipse(in: rect.insetBy(dx: inset, dy: inset))
        p.move(to: CGPoint(x: rect.maxX - rect.width * 0.21, y: rect.minY + rect.height * 0.21))
        p.addLine(to: CGPoint(x: rect.minX + rect.width * 0.21, y: rect.maxY - rect.height * 0.21))
        return p
    }
}

/// "NULL MODE" wordmark in horizon chrome, SF Pro Expanded.
struct Wordmark: View {
    var font: Font = Theme.wordmark
    var tracking: CGFloat = 3.3
    var body: some View {
        Text(verbatim: "NULL MODE")
            .font(font)
            .tracking(tracking)
            .chrome()
            .fixedSize()
            .accessibilityLabel(Text(verbatim: "Null Mode"))
    }
}

/// Screen background with a faint top halo.
struct NullBackground: View {
    var body: some View {
        RadialGradient(colors: [Color(hex: 0x15181C), Theme.background],
                       center: UnitPoint(x: 0.5, y: 0.3), startRadius: 0, endRadius: 520)
            .ignoresSafeArea()
    }
}

/// Titanium switch: compact 34×20 capsule track, titanium when on, ink knob.
struct MetalToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        let on = configuration.isOn
        return Button {
            withAnimation(.easeOut(duration: 0.18)) { configuration.isOn.toggle() }
        } label: {
            HStack(spacing: 12) {
                configuration.label
                Spacer(minLength: 8)
                ZStack(alignment: on ? .trailing : .leading) {
                    Capsule()
                        .fill(on ? AnyShapeStyle(LinearGradient(colors: [Color(hex: 0xFBFCFE), Color(hex: 0x9AA4B5)],
                                                                 startPoint: .top, endPoint: .bottom))
                                 : AnyShapeStyle(Theme.borderStrong))
                    Circle()
                        .fill(on ? Theme.ink : Theme.textSecondary)
                        .frame(width: 16, height: 16)
                        .padding(2)
                }
                .frame(width: 34, height: 20)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityValue(Text(on ? "Activado" : "Desactivado"))
        .accessibilityAddTraits(.isButton)
    }
}

/// Domain pill used in the active view and the menu bar panel.
struct DomainPill: View {
    let domain: String
    var emphasized = false
    var body: some View {
        Text(domain)
            .font(Theme.mono(11, weight: .medium))
            .foregroundStyle(emphasized ? Theme.foreground : Theme.mist)
            .padding(.horizontal, emphasized ? 10 : 8)
            .frame(height: emphasized ? 24 : 22)
            .background(Capsule().fill(emphasized ? Theme.silver.opacity(0.08) : Color.clear))
            .overlay(Capsule().stroke(emphasized ? Theme.silver.opacity(0.4) : Theme.borderStrong))
    }
}
