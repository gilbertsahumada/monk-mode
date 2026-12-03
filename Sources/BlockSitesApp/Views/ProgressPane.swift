import SwiftUI

/// "Progreso" pane.
///
/// The Mac app does not keep a history of past sessions (the only record
/// is the active config, which is deleted when a session ends), so there
/// is nothing honest to chart yet. This pane shows the session that is
/// running, if any, and an explicit empty state otherwise. No sample data.
struct ProgressPane: View {
    @EnvironmentObject var viewModel: BlockViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                PaneTitle("Progreso")

                if viewModel.isBlocking, let config = viewModel.config {
                    current(start: config.startTime, end: config.endTime)
                }

                Panel(padding: 12) {
                    HStack(spacing: 10) {
                        IconSlot {
                            NullGlyph()
                                .stroke(Theme.mist, style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                                .frame(width: 15, height: 15)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Sin historial")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(Theme.foreground)
                            Text("Aquí verás tus sesiones.")
                                .font(.system(size: 12))
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                }
                .frame(maxWidth: 460)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func current(start: Date, end: Date) -> some View {
        let total = max(1, end.timeIntervalSince(start))
        let elapsed = min(total, max(0, total - viewModel.remainingSeconds))
        return Panel(padding: 12) {
            VStack(alignment: .leading, spacing: 8) {
                SectionLabel(text: "Sesión en curso")
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(TimeFormatterBridge.short(Int(elapsed / 60)))
                        .font(Theme.display(28, .heavy))
                        .chrome()
                    Text("de \(TimeFormatterBridge.short(Int((total / 60).rounded())))")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.textSecondary)
                }
                HStack(spacing: 12) {
                    MetaLabel("play", "Desde \(TimeFormatterBridge.clock(start))")
                    MetaLabel("clock", "Hasta \(TimeFormatterBridge.clock(end))")
                }
                MetalProgressBar(fraction: viewModel.progress)
            }
        }
        .frame(maxWidth: 460)
    }
}

/// Thin chrome progress bar (capsule).
struct MetalProgressBar: View {
    var fraction: Double
    var height: CGFloat = 4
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
        .accessibilityValue(Text("\(Int((fraction * 100).rounded())) %"))
    }
}
