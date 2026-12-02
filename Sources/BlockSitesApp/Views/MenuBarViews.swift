import SwiftUI
import AppKit

/// Menu bar item: the ∅ glyph, plus the time left while a lockdown runs.
struct MenuBarLabel: View {
    @ObservedObject var viewModel: BlockViewModel

    var body: some View {
        HStack(spacing: 4) {
            Image(nsImage: MenuBarGlyph.image)
            if viewModel.isBlocking {
                Text(TimeFormatterBridge.countdown(viewModel.remainingSeconds))
                    .monospacedDigit()
            }
        }
        .accessibilityLabel(Text(viewModel.isBlocking
            ? "Null Mode, \(TimeFormatterBridge.countdown(viewModel.remainingSeconds)) left"
            : "Null Mode"))
    }
}

/// Template image of the ∅ for the menu bar (tinted by the system).
enum MenuBarGlyph {
    static let image: NSImage = {
        let size = NSSize(width: 16, height: 16)
        let img = NSImage(size: size, flipped: false) { rect in
            NSColor.black.setStroke()
            let r = rect.insetBy(dx: 2.6, dy: 2.6)
            let circle = NSBezierPath(ovalIn: r)
            circle.lineWidth = 1.6
            circle.stroke()
            let slash = NSBezierPath()
            slash.move(to: NSPoint(x: rect.maxX - 2.2, y: rect.maxY - 2.2))
            slash.line(to: NSPoint(x: rect.minX + 2.2, y: rect.minY + 2.2))
            slash.lineWidth = 1.6
            slash.lineCapStyle = .round
            slash.stroke()
            return true
        }
        img.isTemplate = true
        return img
    }()
}

/// Panel shown when the menu bar item is clicked.
struct MenuBarPanel: View {
    @EnvironmentObject var viewModel: BlockViewModel
    @Environment(\.openWindow) private var openWindow
    @StateObject private var light = MetalLight()

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 14) {
                ZStack {
                    if viewModel.isBlocking {
                        Circle()
                            .trim(from: 0, to: CGFloat(max(0, min(1, 1 - viewModel.progress))))
                            .stroke(Theme.liveRing, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .frame(width: 80, height: 80)
                            .shadow(color: Theme.liveGreen.opacity(0.35), radius: 6)
                    }
                    BrushedDisc(size: 70) {
                        NullGlyph()
                            .stroke(Theme.engraved, style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                            .frame(width: 32, height: 32)
                            .shadow(color: .white.opacity(0.7), radius: 0, y: 1)
                    }
                    .environmentObject(light)
                }
                .frame(width: 84, height: 84)

                VStack(alignment: .leading, spacing: 2) {
                    Text(viewModel.isBlocking ? "LOCKDOWN ACTIVE" : "READY")
                        .font(.system(size: 11, weight: .semibold))
                        .tracking(1.5)
                        .foregroundStyle(Theme.textTertiary)
                    if viewModel.isBlocking {
                        Text(TimeFormatterBridge.countdown(viewModel.remainingSeconds))
                            .font(Theme.display(28, .bold))
                            .monospacedDigit()
                            .foregroundStyle(Theme.foreground)
                        Text("Lifts at \(viewModel.endTimeFormatted)")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.textSecondary)
                    } else {
                        Text("\(TimeFormatterBridge.sites(viewModel.allSitesToBlock.count)) selected")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Theme.foreground)
                    }
                }
            }

            if viewModel.isBlocking, let config = viewModel.config {
                MetalProgressBar(fraction: 1 - viewModel.progress,
                                 fill: LinearGradient(colors: [Color(hex: 0x5BBD74), Color(hex: 0xA7E8B8)],
                                                      startPoint: .leading, endPoint: .trailing))
                FlowLayout(spacing: 6, runSpacing: 6) {
                    ForEach(config.sites.prefix(2), id: \.self) { DomainPill(domain: $0) }
                    if config.sites.count > 2 {
                        DomainPill(domain: "+\(config.sites.count - 2)")
                    }
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                menuButton("Open Null Mode", primary: true) {
                    openWindow(id: NullModeApp.mainWindowID)
                    NSApp.activate(ignoringOtherApps: true)
                }
                menuButton("Quit Null Mode", primary: false) {
                    NSApp.terminate(nil)
                }
            }
            .padding(.top, 10)
            .overlay(alignment: .top) { Rectangle().fill(Color(hex: 0x1C1F23)).frame(height: 1) }
        }
        .padding(16)
        .frame(width: 290)
        .background(Theme.surfaceRaised)
        .preferredColorScheme(.dark)
    }

    private func menuButton(_ title: String, primary: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13))
                .foregroundStyle(primary ? Theme.foreground : Theme.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 6)
                .frame(height: 30)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
