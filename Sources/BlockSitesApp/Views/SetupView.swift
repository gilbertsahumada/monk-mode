import SwiftUI
import NullModeCore

struct SetupView: View {
    @EnvironmentObject var viewModel: BlockViewModel

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header

                    if viewModel.isWaitingForDaemonCleanup {
                        waitingBanner
                    } else if viewModel.needsRecoveryCleanup {
                        recoveryBanner
                    }

                    section("Targets") {
                        LazyVGrid(columns: [
                            GridItem(.flexible(), spacing: 8),
                            GridItem(.flexible(), spacing: 8)
                        ], spacing: 8) {
                            ForEach(PopularSite.allSites) { site in
                                siteToggle(site)
                            }
                        }
                    }

                    section("Custom domains") {
                        customDomainsBlock
                    }

                    section("Duration") {
                        HStack(spacing: 16) {
                            durationField(label: "Hours", value: $viewModel.hours, range: 0...24)
                            durationField(label: "Minutes", value: $viewModel.minutes, range: 0...59)
                            Spacer()
                        }
                    }

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(Theme.body)
                            .foregroundColor(Theme.danger)
                            .fixedSize(horizontal: false, vertical: true)
                    }

                    VStack(spacing: 10) {
                        executeButton
                        Text("Once started, a lockdown cannot be cancelled until the timer ends.")
                            .font(Theme.caption)
                            .foregroundColor(Theme.textMuted)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity)
                    }

                    uninstallRow
                }
                .padding(28)
            }

            statusBar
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

    // MARK: - Header

    private var header: some View {
        HStack(spacing: 12) {
            NullLogo(size: 34)
            VStack(alignment: .leading, spacing: 3) {
                Wordmark(size: 17)
                Text("Distraction blocker for macOS")
                    .font(Theme.caption)
                    .foregroundColor(Theme.textMuted)
            }
            Spacer()
            Text("v1.0.0")
                .font(Theme.caption)
                .foregroundColor(Theme.steel)
        }
    }

    // MARK: - Banners

    @State private var showUninstallConfirm = false

    private var uninstallRow: some View {
        HStack {
            Spacer()
            Button(action: { showUninstallConfirm = true }) {
                Text("Uninstall Null Mode")
                    .font(Theme.caption)
                    .foregroundColor(Theme.steel)
                    .underline()
            }
            .buttonStyle(.plain)
            .disabled(viewModel.isProcessing || viewModel.isBlocking)
        }
        .alert("Uninstall Null Mode?", isPresented: $showUninstallConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Uninstall", role: .destructive) { viewModel.runUninstall() }
        } message: {
            Text("Removes the enforcer daemon, hosts entries, pf anchor, and /Library/Application Support/NullMode. Drag the app to the Trash afterwards to finish.")
        }
    }

    private var waitingBanner: some View {
        HStack(spacing: 10) {
            ProgressView()
                .controlSize(.small)
            Text("Waiting for the daemon to finish cleanup…")
                .font(Theme.body)
                .foregroundColor(Theme.textMuted)
            Spacer()
        }
        .padding(12)
        .card()
    }

    private var recoveryBanner: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Circle().fill(Theme.danger).frame(width: 7, height: 7)
                Text("Stale lockdown detected")
                    .font(Theme.bodyStrong)
                    .foregroundColor(Theme.danger)
                Spacer()
            }
            Text("/etc/hosts still contains block entries from a previous lockdown that was not cleaned up. Sites may still be unreachable. Run cleanup to restore normal access.")
                .font(Theme.body)
                .foregroundColor(Theme.foreground)
                .fixedSize(horizontal: false, vertical: true)
            Button("Run cleanup") { viewModel.runRecoveryCleanup() }
                .buttonStyle(OutlineButtonStyle(tint: Theme.danger))
                .disabled(viewModel.isProcessing)
        }
        .padding(14)
        .card(stroke: Theme.danger.opacity(0.6))
    }

    // MARK: - Custom domains

    private var trimmedPending: String {
        viewModel.pendingDomainInput.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var customDomainsBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                TextField(
                    "",
                    text: $viewModel.pendingDomainInput,
                    prompt: Text("reddit.com")
                        .foregroundColor(Theme.steel)
                )
                .textFieldStyle(.plain)
                .font(Theme.domain)
                .foregroundColor(Theme.foreground)
                .tint(Theme.silver)
                .onSubmit {
                    viewModel.commitPendingDomain()
                }
                Button("Add") { viewModel.commitPendingDomain() }
                    .buttonStyle(OutlineButtonStyle())
                    .disabled(trimmedPending.isEmpty)
            }
            .padding(.leading, 12)
            .padding(.trailing, 6)
            .padding(.vertical, 6)
            .card()

            if let err = viewModel.pendingDomainError {
                Text(err)
                    .font(Theme.caption)
                    .foregroundColor(Theme.danger)
            }

            if !viewModel.customDomains.isEmpty {
                FlowLayout(spacing: 6, runSpacing: 6) {
                    ForEach(viewModel.customDomains, id: \.self) { domain in
                        DomainChip(domain: domain) {
                            viewModel.removeCustomDomain(domain)
                        }
                    }
                }
            } else {
                Text("No custom domains yet. Type one and press Return.")
                    .font(Theme.caption)
                    .foregroundColor(Theme.steel)
            }
        }
    }

    // MARK: - Building blocks

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: title)
            content()
        }
    }

    private func durationField(label: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label.uppercased())
                .font(Theme.caption)
                .tracking(1)
                .foregroundColor(Theme.textMuted)
            HStack(spacing: 0) {
                stepperButton("minus") {
                    if value.wrappedValue > range.lowerBound { value.wrappedValue -= 1 }
                }
                Rectangle().fill(Theme.border).frame(width: Theme.hairline)
                Text(String(format: "%02d", value.wrappedValue))
                    .font(Theme.mono(16, weight: .semibold))
                    .foregroundColor(Theme.foreground)
                    .frame(width: 52, height: 34)
                Rectangle().fill(Theme.border).frame(width: Theme.hairline)
                stepperButton("plus") {
                    if value.wrappedValue < range.upperBound { value.wrappedValue += 1 }
                }
            }
            .fixedSize()
            .card()
        }
    }

    private func stepperButton(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(Theme.silver)
                .frame(width: 32, height: 34)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var executeButton: some View {
        Button(action: { viewModel.showConfirmation = true }) {
            if viewModel.isProcessing {
                HStack(spacing: 8) {
                    ProgressView().controlSize(.small)
                    Text("Processing…")
                }
            } else {
                Text("Execute Lockdown")
            }
        }
        .buttonStyle(ChromeButtonStyle())
        .disabled(!viewModel.canStartBlocking || viewModel.isProcessing)
    }

    private func siteToggle(_ site: PopularSite) -> some View {
        let isSelected = viewModel.selectedSites.contains(site.domain)
        let accent = isSelected ? Theme.foreground : Theme.textMuted
        return Button(action: {
            if isSelected {
                viewModel.selectedSites.remove(site.domain)
            } else {
                viewModel.selectedSites.insert(site.domain)
            }
        }) {
            HStack(spacing: 10) {
                BrandIcon(brand: site.brandIcon, fallback: site.fallbackSymbol, size: 18)
                    .foregroundStyle(accent)
                Text(site.name)
                    .font(Theme.bodyStrong)
                    .foregroundColor(accent)
                Spacer()
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(isSelected ? Theme.silver : Theme.border)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .card(stroke: isSelected ? Theme.silver.opacity(0.7) : Theme.border)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var statusBar: some View {
        HStack(spacing: 14) {
            HStack(spacing: 6) {
                Circle().fill(Theme.steel).frame(width: 6, height: 6)
                Text("Ready")
            }
            Text("\(viewModel.allSitesToBlock.count) targets")
            Text("\(viewModel.hours)h \(String(format: "%02d", viewModel.minutes))m")
            Spacer()
        }
        .font(Theme.caption)
        .foregroundColor(Theme.textMuted)
        .padding(.vertical, 8)
        .padding(.horizontal, 16)
        .background(Theme.surface)
        .overlay(Rectangle().frame(height: Theme.hairline).foregroundColor(Theme.border), alignment: .top)
    }
}
