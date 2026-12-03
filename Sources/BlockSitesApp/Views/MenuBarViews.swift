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
            ? "Null Mode, quedan \(TimeFormatterBridge.countdown(viewModel.remainingSeconds))"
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

/// Panel shown when the menu bar item is clicked (v8 · compacta, 260 pt).
struct MenuBarPanel: View {
    @EnvironmentObject var viewModel: BlockViewModel
    @Environment(\.openWindow) private var openWindow
    @StateObject private var light = MetalLight()

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                ZStack {
                    if viewModel.isBlocking {
                        Circle()
                            .trim(from: 0, to: CGFloat(max(0, min(1, 1 - viewModel.progress))))
                            .stroke(Theme.liveRing, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .frame(width: 54, height: 54)
                            .shadow(color: Theme.liveGreen.opacity(0.35), radius: 5)
                    }
                    BrushedDisc(size: 50) {
                        NullGlyph()
                            .stroke(Theme.engraved, style: StrokeStyle(lineWidth: 1.7, lineCap: .round))
                            .frame(width: 23, height: 23)
                            .shadow(color: .white.opacity(0.75), radius: 0, y: 1)
                    }
                    .environmentObject(light)
                }
                .frame(width: 60, height: 60)

                VStack(alignment: .leading, spacing: 4) {
                    if viewModel.isBlocking {
                        Text(TimeFormatterBridge.countdown(viewModel.remainingSeconds))
                            .font(Theme.display(22, .bold))
                            .monospacedDigit()
                            .foregroundStyle(Theme.foreground)
                        MetaLabel("lock", "Hasta \(viewModel.endTimeFormatted)")
                    } else {
                        Text("Listo")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Theme.foreground)
                        HStack(spacing: 12) {
                            MetaLabel("globe", TimeFormatterBridge.sites(viewModel.allSitesToBlock.count))
                            MetaLabel("clock", TimeFormatterBridge.short(viewModel.hours * 60 + viewModel.minutes))
                        }
                    }
                }
            }

            if viewModel.isBlocking, let config = viewModel.config {
                MetalProgressBar(fraction: 1 - viewModel.progress,
                                 fill: LinearGradient(colors: [Color(hex: 0x5BBD74), Color(hex: 0xA7E8B8)],
                                                      startPoint: .leading, endPoint: .trailing))
                // Two domains and "+N"; one domain if two don't fit untruncated.
                ViewThatFits(in: .horizontal) {
                    pills(config.sites, shown: 2)
                    pills(config.sites, shown: 1)
                }
            }

            VStack(alignment: .leading, spacing: 0) {
                menuButton("Abrir Null Mode", symbol: "arrow.up.forward.square", primary: true) {
                    openWindow(id: NullModeApp.mainWindowID)
                    NSApp.activate(ignoringOtherApps: true)
                }
                menuButton("Salir", symbol: "rectangle.portrait.and.arrow.right", primary: false) {
                    NSApp.terminate(nil)
                }
            }
            .padding(.top, 6)
            .overlay(alignment: .top) { Rectangle().fill(Color(hex: 0x1C1F23)).frame(height: 1) }
        }
        .padding(12)
        .frame(width: 260)
        .background(Theme.surfaceRaised)
        .preferredColorScheme(.dark)
    }

    private func pills(_ sites: [String], shown: Int) -> some View {
        HStack(spacing: 6) {
            ForEach(sites.prefix(shown), id: \.self) { DomainPill(domain: $0).fixedSize() }
            if sites.count > shown {
                DomainPill(domain: "+\(sites.count - shown)").fixedSize()
            }
        }
    }

    private func menuButton(_ title: String, symbol: String, primary: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: symbol)
                    .font(.system(size: 12, weight: .regular))
                    .frame(width: 14)
                Text(title)
                    .font(.system(size: 13))
            }
            .foregroundStyle(primary ? Theme.foreground : Theme.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 6)
            .frame(height: 26)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
