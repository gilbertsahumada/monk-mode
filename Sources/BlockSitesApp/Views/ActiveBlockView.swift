import SwiftUI
import NullModeCore

struct ActiveBlockView: View {
    @EnvironmentObject var viewModel: BlockViewModel

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header

                    countdownRing
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)

                    if let config = viewModel.config {
                        HStack {
                            label("Ends at", value: endTimeFormatter.string(from: config.endTime))
                            Spacer()
                            label("Progress", value: "\(Int(viewModel.progress * 100))%")
                        }
                        .padding(14)
                        .card()
                    }

                    if let config = viewModel.config {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Blocked · \(config.sites.count)")
                            VStack(spacing: 0) {
                                ForEach(Array(config.sites.enumerated()), id: \.element) { idx, site in
                                    if idx > 0 {
                                        Rectangle().fill(Theme.border).frame(height: Theme.hairline)
                                    }
                                    HStack(spacing: 10) {
                                        Image(systemName: "nosign")
                                            .font(.system(size: 11, weight: .semibold))
                                            .foregroundColor(Theme.steel)
                                        Text(site)
                                            .font(Theme.domain)
                                            .foregroundColor(Theme.foreground)
                                        Spacer()
                                        Text("+\(DomainExpander.subdomainCount(for: site)) subdomains")
                                            .font(Theme.caption)
                                            .foregroundColor(Theme.steel)
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 10)
                                }
                            }
                            .card()
                        }
                    }

                    Text("No pause. No override. The timer is the only way out.")
                        .font(Theme.caption)
                        .foregroundColor(Theme.textMuted)
                        .frame(maxWidth: .infinity)
                }
                .padding(28)
            }

            statusBar
        }
    }

    // MARK: - Pieces

    private var header: some View {
        HStack(spacing: 12) {
            NullLogo(size: 30)
            Wordmark(size: 15)
            Spacer()
            HStack(spacing: 7) {
                PulseDot()
                Text("Lockdown active")
                    .font(Theme.bodyStrong)
                    .foregroundColor(Theme.foreground)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .overlay(Capsule().stroke(Theme.border, lineWidth: Theme.hairline))
        }
    }

    private var countdownRing: some View {
        ZStack {
            Circle()
                .stroke(Theme.border, lineWidth: 2)
            Circle()
                .trim(from: 0, to: max(0.002, 1 - viewModel.progress))
                .stroke(Theme.chrome, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.4), value: viewModel.progress)
            VStack(spacing: 6) {
                Text(formatCountdown(viewModel.remainingSeconds))
                    .font(Theme.mono(40, weight: .semibold))
                    .foregroundStyle(Theme.chrome)
                    .monospacedDigit()
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                Text("REMAINING")
                    .font(Theme.caption)
                    .tracking(1.6)
                    .foregroundColor(Theme.textMuted)
            }
            .padding(.horizontal, 24)
        }
        .frame(width: 260, height: 260)
        .accessibilityElement(children: .combine)
    }

    private func label(_ title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title.uppercased())
                .font(Theme.caption)
                .tracking(1)
                .foregroundColor(Theme.textMuted)
            Text(value)
                .font(Theme.mono(15, weight: .semibold))
                .foregroundColor(Theme.foreground)
        }
    }

    private var statusBar: some View {
        HStack(spacing: 14) {
            HStack(spacing: 6) {
                Circle().fill(Theme.danger).frame(width: 6, height: 6)
                Text("Locked")
            }
            Text("\(Int(viewModel.progress * 100))% elapsed")
            Spacer()
            Text(formatCountdown(viewModel.remainingSeconds))
                .font(Theme.mono(11, weight: .medium))
        }
        .font(Theme.caption)
        .foregroundColor(Theme.textMuted)
        .padding(.vertical, 8)
        .padding(.horizontal, 16)
        .background(Theme.surface)
        .overlay(Rectangle().frame(height: Theme.hairline).foregroundColor(Theme.border), alignment: .top)
    }

    private var endTimeFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f
    }

    private func formatCountdown(_ seconds: TimeInterval) -> String {
        let h = Int(seconds) / 3600
        let m = (Int(seconds) % 3600) / 60
        let s = Int(seconds) % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }
}
