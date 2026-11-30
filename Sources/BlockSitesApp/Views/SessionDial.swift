import SwiftUI

/// What the big session dial shows.
enum SessionDialState: Equatable {
    /// Before a lockdown: the engraved ∅ and the chosen duration.
    case idle(durationLabel: String)
    /// During a lockdown: the engraved countdown inside a chrome ring.
    /// `fraction` is the share of time still left (1 → 0).
    case active(remaining: TimeInterval, fraction: Double, endsAt: String)
}

/// The large brushed-steel dial of the Session pane.
///
/// Kept self-contained on purpose: it only takes a `SessionDialState` and
/// knows nothing about the view model, so it can be swapped for a
/// press-and-hold "play" disc without touching the rest of the pane.
struct SessionDial: View {
    var state: SessionDialState
    var size: CGFloat = 288

    private var ringWidth: CGFloat { size * 9 / 288 }
    private var discSize: CGFloat { size - 2 * size * 17 / 288 }

    var body: some View {
        ZStack {
            Circle()
                .fill(ringBase)
            Circle()
                .trim(from: 0, to: ringFraction)
                .stroke(Theme.ringChrome, style: StrokeStyle(lineWidth: ringWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .padding(ringWidth / 2 + 0.5)
                .opacity(isActive ? 1 : 0)
                .animation(.easeOut(duration: 0.9), value: ringFraction)
            Circle()
                .fill(Theme.background)
                .padding(ringWidth)

            BrushedDisc(size: discSize) {
                content
            }
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .combine)
    }

    private var isActive: Bool {
        if case .active = state { return true }
        return false
    }

    private var ringFraction: CGFloat {
        if case let .active(_, fraction, _) = state { return CGFloat(max(0, min(1, fraction))) }
        return 0
    }

    private var ringBase: AnyShapeStyle {
        isActive
            ? AnyShapeStyle(Theme.tile)
            : AnyShapeStyle(LinearGradient(colors: [Color(hex: 0x3A3F46), Color(hex: 0x15181B)],
                                           startPoint: .top, endPoint: .bottom))
    }

    @ViewBuilder
    private var content: some View {
        switch state {
        case let .idle(label):
            VStack(spacing: 6) {
                NullGlyph()
                    .stroke(Theme.engraved, style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
                    .frame(width: size * 0.26, height: size * 0.26)
                    .shadow(color: .white.opacity(0.7), radius: 0, y: 1)
                Text(label)
                    .font(Theme.display(size * 24 / 288, .bold))
                    .engraved()
            }
        case let .active(remaining, _, endsAt):
            VStack(spacing: 4) {
                Text("REMAINING")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(2.4)
                Text(TimeFormatterBridge.countdown(remaining))
                    .font(Theme.display(size * 46 / 288, .bold))
                    .monospacedDigit()
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                Text("until \(endsAt)")
                    .font(.system(size: 12, weight: .semibold))
            }
            .engraved()
            .padding(.horizontal, 24)
        }
    }
}
