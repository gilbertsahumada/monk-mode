import SwiftUI
import NullModeCore

/// Session length as a horizontal ruler (v8, "regla deslizable"): a chrome
/// marker over tick marks from 1 min to 4 h. Snaps to
/// `DurationMath.rulerStops` (1-min steps under 5 min, 5-min steps up to
/// 1 h, 15-min steps above). Drag or click with the mouse; ← → (and ↑ ↓)
/// step one stop when it has keyboard focus.
struct DurationRuler: View {
    /// Selected duration in minutes.
    @Binding var minutes: Int
    var enabled: Bool = true

    @FocusState private var focused: Bool

    private static let stops = DurationMath.rulerStops
    /// Labeled (major) ticks: 1m, 5m, 30m, 1h, 2h, 3h, 4h.
    private static let labels: [Int: String] = [1: "1m", 5: "5m", 30: "30m", 60: "1h", 120: "2h", 180: "3h", 240: "4h"]
    private static let inset: CGFloat = 12
    static let height: CGFloat = 42

    private var index: Int { DurationMath.nearestRulerIndex(to: minutes) }

    var body: some View {
        GeometryReader { geo in
            let step = (geo.size.width - 2 * Self.inset) / CGFloat(Self.stops.count - 1)
            ZStack(alignment: .topLeading) {
                ForEach(Array(Self.stops.enumerated()), id: \.offset) { i, value in
                    let major = Self.labels[value] != nil
                    let x = Self.inset + CGFloat(i) * step
                    Capsule()
                        .fill(i <= index ? (major ? Theme.mist : Theme.textTertiary)
                                         : (major ? Theme.textSecondary : Theme.borderStrong))
                        .frame(width: 1.5, height: major ? 14 : 7)
                        .position(x: x, y: 26 - (major ? 7 : 3.5))
                    if let label = Self.labels[value] {
                        Text(label)
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.textTertiary)
                            .fixedSize()
                            .position(x: x, y: 35)
                    }
                }
                // Marker
                Capsule()
                    .fill(LinearGradient(colors: [Color(hex: 0xFBFCFE), Color(hex: 0xAEB7C6)],
                                         startPoint: .top, endPoint: .bottom))
                    .frame(width: 3, height: 26)
                    .shadow(color: Theme.silver.opacity(focused ? 0.5 : 0.2), radius: focused ? 4 : 2)
                    .position(x: Self.inset + CGFloat(index) * step, y: 14)
                    .animation(.easeOut(duration: 0.12), value: index)
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { g in
                        guard enabled else { return }
                        focused = true
                        let i = Int(((g.location.x - Self.inset) / step).rounded())
                        select(min(Self.stops.count - 1, max(0, i)))
                    }
            )
        }
        .frame(height: Self.height)
        .opacity(enabled ? 1 : 0.5)
        .focusable(enabled)
        .focused($focused)
        .onMoveCommand { direction in
            guard enabled else { return }
            switch direction {
            case .left, .down: select(max(0, index - 1))
            case .right, .up: select(min(Self.stops.count - 1, index + 1))
            @unknown default: break
            }
        }
        .accessibilityElement()
        .accessibilityLabel(Text("Duración"))
        .accessibilityValue(Text(TimeFormatterBridge.short(Self.stops[index])))
        .accessibilityAdjustableAction { direction in
            guard enabled else { return }
            switch direction {
            case .increment: select(min(Self.stops.count - 1, index + 1))
            case .decrement: select(max(0, index - 1))
            @unknown default: break
            }
        }
    }

    private func select(_ i: Int) {
        let value = Self.stops[i]
        if value != minutes { minutes = value }
    }
}
