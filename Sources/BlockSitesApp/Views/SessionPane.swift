import SwiftUI
import NullModeCore

/// "Session" pane. Left: the disc (the one primary action) with the hint or
/// the time left below it. Right: duration before a lockdown; the blocked
/// sites while one runs.
struct SessionPane: View {
    @EnvironmentObject var viewModel: BlockViewModel
    @AppStorage(AppSettings.showMenuBarIconKey) private var showMenuBarIcon = true
    @State private var holding = false

    private var currentMinutes: Int { viewModel.hours * 60 + viewModel.minutes }
    private var canStart: Bool { viewModel.canStartBlocking && !viewModel.isProcessing }

    var body: some View {
        HStack(alignment: .top, spacing: 40) {
            discColumn
                .frame(width: 330)
                .frame(maxHeight: .infinity)

            Group {
                if viewModel.isBlocking {
                    activeColumn
                } else {
                    idleColumn
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(.top, 6)
        }
        .animation(.easeInOut(duration: 0.4), value: viewModel.isBlocking)
        .alert("Start lockdown?", isPresented: $viewModel.showConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Execute Lockdown", role: .destructive) {
                viewModel.startBlocking()
            }
        } message: {
            let sites = viewModel.allSitesToBlock
            let duration = TimeFormatter.formatDurationShort(viewModel.totalDurationSeconds)
            Text("Block \(sites.count) target(s) for \(duration).\n\nThis cannot be undone until the timer expires.")
        }
    }

    // MARK: - Disc column

    private var discColumn: some View {
        VStack(spacing: 18) {
            SessionDial(
                state: viewModel.isBlocking ? .active(fraction: 1 - viewModel.progress) : .idle,
                enabled: canStart,
                onHoldingChanged: { holding = $0 },
                onHoldComplete: { viewModel.showConfirmation = true }
            )

            ZStack(alignment: .top) {
                if viewModel.isBlocking {
                    VStack(spacing: 4) {
                        Text(TimeFormatterBridge.countdown(viewModel.remainingSeconds))
                            .font(Theme.display(50, .heavy))
                            .monospacedDigit()
                            .chrome()
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                        Text("left · until \(viewModel.endTimeFormatted)")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textSecondary)
                    }
                    .transition(.opacity.combined(with: .offset(y: 16)))
                } else {
                    VStack(spacing: 6) {
                        Text(hint)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Theme.mist)
                        Text(rule)
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textTertiary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .transition(.opacity)
                }
            }
            .frame(height: 86, alignment: .top)
        }
    }

    private var hint: String {
        if viewModel.isProcessing { return "Starting…" }
        if viewModel.allSitesToBlock.isEmpty { return "Pick a site in Sites first" }
        if currentMinutes == 0 { return "Set a duration first" }
        return holding ? "Keep holding…" : "Hold the disc to start"
    }

    private var rule: String {
        "Blocks \(TimeFormatterBridge.sites(viewModel.allSitesToBlock.count)) for \(TimeFormatterBridge.long(currentMinutes))"
    }

    // MARK: - Idle

    private var idleColumn: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(greeting)
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.textSecondary)
                    Text("How long are you going offline?")
                        .font(Theme.display(30, .bold))
                        .foregroundStyle(Theme.foreground)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if viewModel.isWaitingForDaemonCleanup {
                    waitingBanner
                } else if viewModel.needsRecoveryCleanup {
                    recoveryBanner
                }

                DurationPicker()

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.system(size: 13))
                        .foregroundColor(Theme.danger)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 12)
        }
        .transition(.opacity)
    }

    private var greeting: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 5..<12: return "Good morning"
        case 12..<19: return "Good afternoon"
        default: return "Good evening"
        }
    }

    private var waitingBanner: some View {
        Panel {
            HStack(spacing: 10) {
                ProgressView().controlSize(.small)
                Text("Waiting for the daemon to finish cleanup…")
                    .font(.system(size: 13))
                    .foregroundColor(Theme.textSecondary)
            }
        }
    }

    private var recoveryBanner: some View {
        Panel(stroke: Theme.danger.opacity(0.6)) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Circle().fill(Theme.danger).frame(width: 6, height: 6)
                    Text("Stale lockdown detected")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(Theme.danger)
                }
                Text("/etc/hosts still contains block entries from a previous lockdown that was not cleaned up. Sites may still be unreachable. Run cleanup to restore normal access.")
                    .font(.system(size: 13))
                    .foregroundColor(Theme.foreground)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Run cleanup") { viewModel.runRecoveryCleanup() }
                    .buttonStyle(OutlineButtonStyle(tint: Theme.danger))
                    .disabled(viewModel.isProcessing)
            }
        }
    }

    // MARK: - Active

    private var activeColumn: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Everything can wait.")
                .font(Theme.display(30, .bold))
                .foregroundStyle(Theme.foreground)

            if let config = viewModel.config {
                Panel {
                    VStack(alignment: .leading, spacing: 12) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(TimeFormatterBridge.sites(config.sites.count)) blocked")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Theme.foreground)
                            HStack(spacing: 5) {
                                Image(systemName: "lock.fill")
                                    .font(.system(size: 9, weight: .bold))
                                Text("Can't be cancelled")
                                    .font(.system(size: 12))
                            }
                            .foregroundStyle(Theme.textSecondary)
                        }
                        FlowLayout(spacing: 8, runSpacing: 8) {
                            ForEach(config.sites, id: \.self) { site in
                                DomainPill(domain: site, emphasized: true)
                            }
                        }
                    }
                }
            }

            Text(showMenuBarIcon
                 ? "It lifts on its own at the end time, even if you quit the app or restart your Mac. The remaining time also shows in the menu bar, next to ∅."
                 : "It lifts on its own at the end time, even if you quit the app or restart your Mac.")
                .font(.system(size: 13))
                .lineSpacing(3)
                .foregroundStyle(Theme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .transition(.opacity.combined(with: .offset(y: 20)))
    }
}
