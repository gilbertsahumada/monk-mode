import SwiftUI
import NullModeCore

/// "Session" pane: the dial on the left, duration + start (or the active
/// lockdown) on the right.
struct SessionPane: View {
    @EnvironmentObject var viewModel: BlockViewModel
    @AppStorage(AppSettings.showMenuBarIconKey) private var showMenuBarIcon = true

    private var currentMinutes: Int { viewModel.hours * 60 + viewModel.minutes }

    var body: some View {
        HStack(alignment: .top, spacing: 44) {
            SessionDial(state: dialState)
                .frame(width: 300)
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

    private var dialState: SessionDialState {
        if viewModel.isBlocking {
            return .active(remaining: viewModel.remainingSeconds,
                           fraction: 1 - viewModel.progress,
                           endsAt: viewModel.endTimeFormatted)
        }
        return .idle(durationLabel: TimeFormatterBridge.short(currentMinutes).uppercased())
    }

    // MARK: - Idle

    private var idleColumn: some View {
        VStack(alignment: .leading, spacing: 0) {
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

                    ruleSentence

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

            HoldToExecuteButton(
                enabled: viewModel.canStartBlocking && !viewModel.isProcessing,
                processing: viewModel.isProcessing
            ) {
                viewModel.showConfirmation = true
            }
            .padding(.top, 8)
        }
    }

    private var greeting: String {
        switch Calendar.current.component(.hour, from: Date()) {
        case 5..<12: return "Good morning"
        case 12..<19: return "Good afternoon"
        default: return "Good evening"
        }
    }

    private var ruleSentence: some View {
        let count = viewModel.allSitesToBlock.count
        let sites = Text(TimeFormatterBridge.sites(count)).foregroundColor(Theme.foreground)
        let duration = Text(TimeFormatterBridge.long(currentMinutes)).foregroundColor(Theme.foreground)
        let text: Text = count == 0
            ? Text("Pick at least one site in Sites to start a lockdown.")
            : Text("Blocks ") + sites + Text(" in every browser for ") + duration + Text(". It can't be cancelled until it ends.")
        return text
            .font(.system(size: 14))
            .lineSpacing(3)
            .foregroundColor(Theme.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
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
            VStack(alignment: .leading, spacing: 6) {
                Text("Lockdown in progress")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.textSecondary)
                Text("Everything can wait.")
                    .font(Theme.display(30, .bold))
                    .foregroundStyle(Theme.foreground)
            }

            if let config = viewModel.config {
                Panel {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionLabel(text: "Blocked")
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
    }
}
