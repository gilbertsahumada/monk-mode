import SwiftUI

/// What the session disc shows.
enum SessionDialState: Equatable {
    /// Before a lockdown: an engraved ▶. The disc itself is the start button.
    case idle
    /// During a lockdown: the engraved ∅ inside a green ring.
    /// `fraction` is the share of time still left (1 → 0).
    case active(fraction: Double)
}

/// The large brushed-steel disc of the Session pane, and the app's one
/// primary action: hold the mouse button on it for `holdDuration` to start.
///
/// - Holding: the disc sinks to 0.97 and a silver ring fills around it.
///   Releasing early empties the ring.
/// - Completing: the disc sinks to 0.92, springs back and calls
///   `onHoldComplete` — the caller then shows the existing confirmation
///   alert and the administrator password dialog.
/// - Active: ▶ cross-fades into ∅ and a soft green ring drains with the
///   time left.
///
/// The view knows nothing about the view model; time and copy live in the pane.
struct SessionDial: View {
    var state: SessionDialState
    var enabled: Bool = true
    var size: CGFloat = 288
    var onHoldingChanged: (Bool) -> Void = { _ in }
    var onHoldComplete: () -> Void = {}

    static let holdDuration: Double = 1.2

    @State private var holdProgress: CGFloat = 0
    @State private var holding = false
    @State private var sunk = false

    private var ringWidth: CGFloat { size * 9 / 288 }
    private var discSize: CGFloat { size - 2 * size * 17 / 288 }

    private var isActive: Bool {
        if case .active = state { return true }
        return false
    }

    private var liveFraction: CGFloat {
        if case let .active(fraction) = state { return CGFloat(max(0, min(1, fraction))) }
        return 0
    }

    var body: some View {
        ZStack {
            // Soft green halo while a lockdown runs.
            Circle()
                .fill(RadialGradient(stops: [
                    .init(color: Theme.liveGreen.opacity(0.20), location: 0.78),
                    .init(color: Theme.liveGreen.opacity(0), location: 1),
                ], center: .center, startRadius: 0, endRadius: (size + 36) / 2))
                .frame(width: size + 36, height: size + 36)
                .opacity(isActive ? 1 : 0)

            Circle()
                .fill(isActive
                      ? AnyShapeStyle(Color(hex: 0x13251A))
                      : AnyShapeStyle(LinearGradient(colors: [Color(hex: 0x3A3F46), Color(hex: 0x15181B)],
                                                     startPoint: .top, endPoint: .bottom)))
                .frame(width: size, height: size)

            // Hold-to-start ring (silver).
            ring(Theme.ringChrome, trim: holdProgress)
                .opacity(holding && !isActive ? 1 : 0)

            // Time-left ring (green).
            ring(Theme.liveRing, trim: liveFraction)
                .opacity(isActive ? 1 : 0)
                .animation(.easeOut(duration: 0.9), value: liveFraction)

            Circle()
                .fill(Theme.background)
                .frame(width: size - 2 * ringWidth, height: size - 2 * ringWidth)

            BrushedDisc(size: discSize) {
                ZStack {
                    PlayGlyph()
                        .fill(Theme.engraved)
                        .overlay(PlayGlyph().stroke(Theme.engraved, style: StrokeStyle(lineWidth: 2, lineJoin: .round)))
                        .frame(width: size * 74 / 288, height: size * 74 / 288)
                        .offset(x: size * 8 / 288)
                        .shadow(color: .white.opacity(0.75), radius: 0, y: 1)
                        .opacity(isActive ? 0 : (enabled ? 1 : 0.45))
                        .scaleEffect(isActive ? 0.7 : 1)
                    NullGlyph()
                        .stroke(Theme.engraved, style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
                        .frame(width: size * 0.36, height: size * 0.36)
                        .shadow(color: .white.opacity(0.75), radius: 0, y: 1)
                        .opacity(isActive ? 1 : 0)
                        .scaleEffect(isActive ? 1 : 1.2)
                }
            }
            .scaleEffect(sunk ? 0.92 : (holding ? 0.97 : 1))
            .contentShape(Circle())
            .onLongPressGesture(minimumDuration: Self.holdDuration, maximumDistance: 40) {
                guard canHold else { return }
                complete()
            } onPressingChanged: { pressing in
                guard canHold else { return }
                setHolding(pressing)
            }
        }
        .frame(width: size + 36, height: size + 36)
        .animation(.easeInOut(duration: 0.5), value: isActive)
        .accessibilityElement()
        .accessibilityLabel(Text(isActive ? "Null Mode is on" : "Start lockdown"))
        .accessibilityHint(Text(canHold ? "Press and hold to start" : ""))
        .accessibilityAddTraits(canHold ? .isButton : [])
        .accessibilityAction { if canHold { onHoldComplete() } }
    }

    private var canHold: Bool { enabled && !isActive }

    private func ring<S: ShapeStyle>(_ style: S, trim: CGFloat) -> some View {
        Circle()
            .trim(from: 0, to: trim)
            .stroke(style, style: StrokeStyle(lineWidth: ringWidth, lineCap: .round))
            .rotationEffect(.degrees(-90))
            .frame(width: size - ringWidth - 1, height: size - ringWidth - 1)
    }

    private func setHolding(_ pressing: Bool) {
        if pressing {
            withAnimation(.easeOut(duration: 0.15)) { holding = true }
            withAnimation(.linear(duration: Self.holdDuration)) { holdProgress = 1 }
        } else if !sunk {
            withAnimation(.easeOut(duration: 0.25)) {
                holding = false
                holdProgress = 0
            }
        }
        onHoldingChanged(pressing)
    }

    private func complete() {
        withAnimation(.easeOut(duration: 0.12)) { sunk = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
            withAnimation(.interpolatingSpring(stiffness: 260, damping: 11)) {
                sunk = false
                holding = false
            }
            withAnimation(.easeOut(duration: 0.3)) { holdProgress = 0 }
            onHoldingChanged(false)
            onHoldComplete()
        }
    }
}

/// Rounded "play" triangle, same geometry as the design (24-pt grid).
struct PlayGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        let ox = rect.minX, oy = rect.minY
        var p = Path()
        p.move(to: CGPoint(x: ox + 7.4 * s, y: oy + 4.2 * s))
        p.addLine(to: CGPoint(x: ox + 20.4 * s, y: oy + 12 * s))
        p.addLine(to: CGPoint(x: ox + 7.4 * s, y: oy + 19.8 * s))
        p.closeSubpath()
        return p
    }
}
