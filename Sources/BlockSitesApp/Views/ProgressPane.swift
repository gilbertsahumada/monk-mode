import SwiftUI

/// "Progress" pane.
///
/// The Mac app does not keep a history of past lockdowns (the only record
/// is the active config, which is deleted when a lockdown ends), so there
/// is nothing honest to chart yet. This pane shows the lockdown that is
/// running, if any, and an explicit empty state otherwise. No sample data.
struct ProgressPane: View {
    @EnvironmentObject var viewModel: BlockViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                PaneTitle("Progress")

                if viewModel.isBlocking, let config = viewModel.config {
                    current(start: config.startTime, end: config.endTime)
                }

                Panel(padding: 22) {
                    VStack(alignment: .leading, spacing: 10) {
                        NullGlyph()
                            .stroke(Theme.textTertiary, style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                            .frame(width: 34, height: 34)
                        Text("No history yet")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Theme.foreground)
                        Text("Null Mode for Mac doesn't keep a record of past lockdowns, so there's nothing to chart here yet. When history is added, your time in Null Mode will show up on this page.")
                            .font(.system(size: 13))
                            .lineSpacing(3)
                            .foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: 620)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func current(start: Date, end: Date) -> some View {
        let total = max(1, end.timeIntervalSince(start))
        let elapsed = min(total, max(0, total - viewModel.remainingSeconds))
        return Panel(padding: 22) {
            VStack(alignment: .leading, spacing: 12) {
                SectionLabel(text: "Current lockdown")
                Text(TimeFormatterBridge.short(Int(elapsed / 60)))
                    .font(Theme.display(44, .heavy))
                    .chrome()
                Text("of \(TimeFormatterBridge.short(Int((total / 60).rounded()))) · started \(TimeFormatterBridge.clock(start)), lifts \(TimeFormatterBridge.clock(end))")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                MetalProgressBar(fraction: viewModel.progress)
            }
        }
        .frame(maxWidth: 620)
    }
}

/// Thin chrome progress bar (capsule).
struct MetalProgressBar: View {
    var fraction: Double
    var height: CGFloat = 6
    var fill: LinearGradient = LinearGradient(colors: [Color(hex: 0xAEB7C6), Color(hex: 0xF8FAFC)],
                                              startPoint: .leading, endPoint: .trailing)

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.tile)
                Capsule()
                    .fill(fill)
                    .frame(width: geo.size.width * CGFloat(max(0, min(1, fraction))))
                    .animation(.linear(duration: 1), value: fraction)
            }
        }
        .frame(height: height)
        .accessibilityElement()
        .accessibilityValue(Text("\(Int((fraction * 100).rounded())) percent"))
    }
}
