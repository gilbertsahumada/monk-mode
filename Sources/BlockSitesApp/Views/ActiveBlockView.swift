import SwiftUI
import NullModeCore

struct ActiveBlockView: View {
    @EnvironmentObject var viewModel: BlockViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header

                VStack(alignment: .leading, spacing: 6) {
                    Text("Lockdown in progress")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textSecondary)
                    Text("Everything can wait.")
                        .font(Theme.display(24))
                        .foregroundStyle(Theme.foreground)
                }
                .padding(.top, 22)

                dial
                    .frame(maxWidth: .infinity)
                    .padding(.top, 26)

                if let config = viewModel.config {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionLabel(text: "Blocked · \(config.sites.count)")
                        VStack(spacing: 0) {
                            ForEach(Array(config.sites.enumerated()), id: \.element) { idx, site in
                                if idx > 0 {
                                    Rectangle().fill(Theme.border).frame(height: 1)
                                }
                                HStack(spacing: 10) {
                                    Image(systemName: "nosign")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundColor(Theme.textTertiary)
                                    Text(site)
                                        .font(Theme.domain)
                                        .foregroundColor(Theme.foreground)
                                    Spacer()
                                    Text("+\(DomainExpander.subdomainCount(for: site)) subdomains")
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundColor(Theme.textTertiary)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                            }
                        }
                        .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Theme.border))
                    }
                    .padding(.top, 28)
                }

                Text("No pause. No override. The timer is the only way out.")
                    .font(.system(size: 12))
                    .foregroundColor(Theme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 22)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 22)
        }
    }

    // MARK: - Pieces

    private var header: some View {
        HStack {
            Wordmark()
            Spacer()
            HStack(spacing: 7) {
                PulseDot()
                Text("ACTIVE")
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(1.5)
            }
            .foregroundStyle(Theme.mist)
            .padding(.horizontal, 12)
            .frame(height: 26)
            .background(Theme.surfaceRaised, in: Capsule())
            .overlay(Capsule().stroke(Theme.borderStrong))
        }
    }

    /// Brushed steel disc with the remaining time engraved, wrapped in a
    /// chrome progress ring that shrinks as time runs out.
    private var dial: some View {
        let fraction = max(0, min(1, 1 - viewModel.progress))
        return ZStack {
            Circle()
                .fill(Theme.tile)
                .frame(width: 272, height: 272)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(Theme.ringChrome, style: StrokeStyle(lineWidth: 8))
                .rotationEffect(.degrees(-90))
                .frame(width: 264, height: 264)
                .animation(.linear(duration: 1), value: fraction)
            Circle().fill(Theme.background).frame(width: 256, height: 256)

            BrushedDisc(size: 242) {
                VStack(spacing: 4) {
                    Text("REMAINING")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(2.4)
                    Text(formatCountdown(viewModel.remainingSeconds))
                        .font(Theme.display(40, .bold))
                        .monospacedDigit()
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                    if let config = viewModel.config {
                        Text("until \(endTimeFormatter.string(from: config.endTime))")
                            .font(.system(size: 12, weight: .semibold))
                    }
                }
                .engraved()
                .padding(.horizontal, 26)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var endTimeFormatter: DateFormatter {
        let f = DateFormatter()
        f.timeStyle = .short
        f.dateStyle = .none
        return f
    }

    private func formatCountdown(_ seconds: TimeInterval) -> String {
        let s = max(0, Int(seconds))
        let h = s / 3600, m = (s / 60) % 60, x = s % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, x) : String(format: "%02d:%02d", m, x)
    }
}
