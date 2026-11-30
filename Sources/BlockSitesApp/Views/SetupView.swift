import SwiftUI
import NullModeCore

struct SetupView: View {
    @EnvironmentObject var viewModel: BlockViewModel

    /// Duration presets in minutes — same as the iPhone app.
    private static let presets = [25, 60, 120, 240]

    @State private var showUninstallConfirm = false
    @State private var showCustomDuration = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    header

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Lockdown")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.textSecondary)
                        Text("How long are you going offline?")
                            .font(Theme.display(24))
                            .foregroundStyle(Theme.foreground)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, 22)

                    dial
                        .frame(maxWidth: .infinity)
                        .padding(.top, 24)

                    VStack(alignment: .leading, spacing: 22) {
                        if viewModel.isWaitingForDaemonCleanup {
                            waitingBanner
                        } else if viewModel.needsRecoveryCleanup {
                            recoveryBanner
                        }

                        durationBlock

                        VStack(alignment: .leading, spacing: 10) {
                            SectionLabel(text: "Targets")
                            LazyVGrid(columns: [
                                GridItem(.flexible(), spacing: 8),
                                GridItem(.flexible(), spacing: 8)
                            ], spacing: 8) {
                                ForEach(PopularSite.allSites) { site in
                                    siteToggle(site)
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 10) {
                            SectionLabel(text: "Custom domains")
                            customDomainsBlock
                        }

                        if let error = viewModel.errorMessage {
                            Text(error)
                                .font(.system(size: 13))
                                .foregroundColor(Theme.danger)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        uninstallRow
                    }
                    .padding(.top, 26)
                }
                .padding(.horizontal, 28)
                .padding(.top, 22)
                .padding(.bottom, 24)
            }

            bottomBar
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

    // MARK: - Header + dial

    private var header: some View {
        HStack {
            Wordmark()
            Spacer()
            Text(verbatim: "v1.0.0")
                .font(.system(size: 10, weight: .heavy))
                .tracking(1.5)
                .foregroundStyle(Theme.textSecondary)
                .padding(.horizontal, 8)
                .frame(height: 24)
                .overlay(Capsule().stroke(Theme.borderStrong))
        }
    }

    private var dial: some View {
        ZStack {
            Circle()
                .fill(LinearGradient(colors: [Color(hex: 0x3A3F46), Color(hex: 0x15181B)], startPoint: .top, endPoint: .bottom))
                .frame(width: 232, height: 232)
            Circle().fill(Theme.background).frame(width: 216, height: 216)
            BrushedDisc(size: 204) {
                VStack(spacing: 6) {
                    NullGlyph()
                        .stroke(Theme.engraved, style: StrokeStyle(lineWidth: 2.6, lineCap: .round))
                        .frame(width: 64, height: 64)
                        .shadow(color: .white.opacity(0.7), radius: 0, y: 1)
                    Text(durationLabel(currentMinutes))
                        .font(Theme.display(20, .bold))
                        .engraved()
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Duration

    private var currentMinutes: Int { viewModel.hours * 60 + viewModel.minutes }

    private var durationBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                SectionLabel(text: "Duration")
                Spacer()
                Button(showCustomDuration ? "Done" : "Custom") {
                    withAnimation(.easeOut(duration: 0.2)) { showCustomDuration.toggle() }
                }
                .buttonStyle(.plain)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.mist)
                .underline()
            }
            HStack(spacing: 8) {
                ForEach(Self.presets, id: \.self) { mins in
                    Button {
                        viewModel.hours = mins / 60
                        viewModel.minutes = mins % 60
                    } label: {
                        MetalChip(text: Text(chipLabel(mins)), selected: currentMinutes == mins)
                    }
                    .buttonStyle(.plain)
                }
            }
            if showCustomDuration {
                HStack(spacing: 16) {
                    durationField(label: "Hours", value: $viewModel.hours, range: 0...24)
                    durationField(label: "Minutes", value: $viewModel.minutes, range: 0...59)
                    Spacer()
                }
                .transition(.opacity)
            }
        }
    }

    private func durationField(label: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        HStack(spacing: 10) {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Theme.textSecondary)
            HStack(spacing: 0) {
                stepperButton("minus") {
                    if value.wrappedValue > range.lowerBound { value.wrappedValue -= 1 }
                }
                Text(String(format: "%02d", value.wrappedValue))
                    .font(Theme.display(14, .bold))
                    .monospacedDigit()
                    .foregroundStyle(Theme.foreground)
                    .frame(width: 44, height: 32)
                stepperButton("plus") {
                    if value.wrappedValue < range.upperBound { value.wrappedValue += 1 }
                }
            }
            .background(Theme.surface, in: Capsule())
            .overlay(Capsule().stroke(Theme.borderStrong))
        }
    }

    private func stepperButton(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(Theme.silver)
                .frame(width: 30, height: 32)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Targets

    private func siteToggle(_ site: PopularSite) -> some View {
        let isSelected = viewModel.selectedSites.contains(site.domain)
        let accent = isSelected ? Theme.foreground : Theme.textSecondary
        return Button(action: {
            if isSelected {
                viewModel.selectedSites.remove(site.domain)
            } else {
                viewModel.selectedSites.insert(site.domain)
            }
        }) {
            HStack(spacing: 10) {
                BrandIcon(brand: site.brandIcon, fallback: site.fallbackSymbol, size: 17)
                    .foregroundStyle(accent)
                Text(site.name)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(accent)
                Spacer()
                ZStack {
                    if isSelected {
                        Circle().fill(Theme.titaniumSoft)
                        Circle().stroke(.black, lineWidth: 1)
                        Image(systemName: "checkmark")
                            .font(.system(size: 8, weight: .heavy))
                            .foregroundColor(Theme.ink)
                    } else {
                        Circle().stroke(Theme.borderStrong, lineWidth: 1)
                    }
                }
                .frame(width: 16, height: 16)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 11)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(isSelected ? Theme.silver.opacity(0.55) : Theme.borderStrong))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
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
                    prompt: Text("reddit.com").foregroundColor(Theme.textTertiary)
                )
                .textFieldStyle(.plain)
                .font(Theme.domain)
                .foregroundColor(Theme.foreground)
                .tint(Theme.silver)
                .onSubmit { viewModel.commitPendingDomain() }
                Button("Add") { viewModel.commitPendingDomain() }
                    .buttonStyle(OutlineButtonStyle())
                    .disabled(trimmedPending.isEmpty)
            }
            .padding(.leading, 14)
            .padding(.trailing, 6)
            .padding(.vertical, 6)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Theme.borderStrong))

            if let err = viewModel.pendingDomainError {
                Text(err)
                    .font(.system(size: 11, weight: .medium))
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
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Theme.textTertiary)
            }
        }
    }

    // MARK: - Banners

    private var uninstallRow: some View {
        HStack {
            Spacer()
            Button(action: { showUninstallConfirm = true }) {
                Text("Uninstall Null Mode")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Theme.textTertiary)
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

    // MARK: - Bottom bar

    private var bottomBar: some View {
        VStack(spacing: 10) {
            ruleSentence
            HoldToExecuteButton(
                enabled: viewModel.canStartBlocking && !viewModel.isProcessing,
                processing: viewModel.isProcessing
            ) {
                viewModel.showConfirmation = true
            }
        }
        .padding(.horizontal, 28)
        .padding(.top, 14)
        .padding(.bottom, 18)
        .background(
            Theme.background
                .overlay(Rectangle().fill(Theme.border).frame(height: 1), alignment: .top)
        )
    }

    private var ruleSentence: some View {
        let count = viewModel.allSitesToBlock.count
        let targets = count == 1 ? "1 site" : "\(count) sites"
        return Text("Blocks \(targets) for \(durationLong(currentMinutes)). No pause, no override.")
            .font(.system(size: 12))
            .foregroundStyle(Theme.textSecondary)
            .frame(maxWidth: .infinity)
    }

    // MARK: - Text

    private func chipLabel(_ mins: Int) -> String {
        mins < 60 ? "\(mins) min" : "\(mins / 60) h"
    }

    private func durationLabel(_ mins: Int) -> String {
        let h = mins / 60, m = mins % 60
        switch (h, m) {
        case (0, _): return "\(m) MIN"
        case (_, 0): return "\(h) H"
        default: return "\(h) H \(m) MIN"
        }
    }

    private func durationLong(_ mins: Int) -> String {
        let h = mins / 60, m = mins % 60
        let hp = h == 1 ? "1 hour" : "\(h) hours"
        let mp = m == 1 ? "1 minute" : "\(m) minutes"
        switch (h, m) {
        case (0, _): return mp
        case (_, 0): return hp
        default: return "\(hp) \(mp)"
        }
    }
}

/// "Hold to Execute Lockdown": a titanium capsule that must be held for
/// 1.2 s. Completing the hold opens the existing confirmation alert, which in
/// turn triggers the macOS password dialog — the hold adds deliberateness,
/// it does not replace either step.
struct HoldToExecuteButton: View {
    var enabled: Bool
    var processing: Bool
    var onComplete: () -> Void

    @State private var progress: CGFloat = 0
    @State private var holding = false

    private let holdDuration: Double = 1.2

    var body: some View {
        ZStack(alignment: .leading) {
            if enabled {
                TitaniumSurface()
            } else {
                Theme.surface
            }
            GeometryReader { geo in
                Rectangle()
                    .fill(Color.black.opacity(0.22))
                    .frame(width: geo.size.width * progress)
            }
            HStack(spacing: 8) {
                if processing {
                    ProgressView().controlSize(.small)
                }
                Text(label)
                    .font(.system(size: 15, weight: .bold))
            }
            .foregroundStyle(enabled ? Theme.ink : Theme.textTertiary)
            .frame(maxWidth: .infinity)
        }
        .frame(height: 52)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(enabled ? Color.black : Theme.borderStrong, lineWidth: 1))
        .shadow(color: Theme.silver.opacity(enabled ? 0.18 : 0), radius: 15, y: 10)
        .contentShape(Capsule())
        .onLongPressGesture(minimumDuration: holdDuration, maximumDistance: 40) {
            guard enabled else { return }
            holding = false
            progress = 0
            onComplete()
        } onPressingChanged: { pressing in
            guard enabled else { return }
            holding = pressing
            if pressing {
                withAnimation(.linear(duration: holdDuration)) { progress = 1 }
            } else {
                withAnimation(.easeOut(duration: 0.2)) { progress = 0 }
            }
        }
        .accessibilityElement()
        .accessibilityLabel(Text("Execute Lockdown"))
        .accessibilityHint(Text("Press and hold to start"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { if enabled { onComplete() } }
    }

    private var label: String {
        if processing { return "Processing…" }
        if holding { return "Keep holding…" }
        return "Hold to Execute Lockdown"
    }
}
