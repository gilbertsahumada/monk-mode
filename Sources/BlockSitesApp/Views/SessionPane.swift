import SwiftUI
import NullModeCore

/// "Sesión" pane (v8 · compacta). Left: the disc (the one primary action,
/// hold to start) with a short hint or the time left below it. Right: the
/// session length on a ruler before a session; the blocked sites while one
/// runs. Both columns keep a fixed width and stay centered.
struct SessionPane: View {
    @EnvironmentObject var viewModel: BlockViewModel
    @State private var holding = false

    private var currentMinutes: Int { viewModel.hours * 60 + viewModel.minutes }
    private var canStart: Bool { viewModel.canStartBlocking && !viewModel.isProcessing }

    var body: some View {
        HStack(alignment: .center, spacing: 24) {
            discColumn
                .frame(width: 190)

            Group {
                if viewModel.isBlocking {
                    activeColumn
                } else {
                    idleColumn
                }
            }
            .frame(width: 300, alignment: .leading)
            .padding(.bottom, 40)
        }
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.easeInOut(duration: 0.4), value: viewModel.isBlocking)
        .alert("¿Empezar la sesión?", isPresented: $viewModel.showConfirmation) {
            Button("Cancelar", role: .cancel) {}
            Button("Empezar", role: .destructive) {
                viewModel.startBlocking()
            }
        } message: {
            let sites = viewModel.allSitesToBlock
            let duration = TimeFormatter.formatDurationShort(viewModel.totalDurationSeconds)
            Text("Bloquea \(TimeFormatterBridge.sites(sites.count)) durante \(duration). No se puede cancelar hasta que termine.")
        }
    }

    // MARK: - Disc column

    private var discColumn: some View {
        VStack(spacing: 10) {
            SessionDial(
                state: viewModel.isBlocking ? .active(fraction: 1 - viewModel.progress) : .idle,
                enabled: canStart,
                onHoldingChanged: { holding = $0 },
                onHoldComplete: { viewModel.showConfirmation = true }
            )

            ZStack(alignment: .top) {
                if viewModel.isBlocking {
                    VStack(spacing: 2) {
                        Text(TimeFormatterBridge.countdown(viewModel.remainingSeconds))
                            .font(Theme.display(32, .heavy))
                            .monospacedDigit()
                            .chrome()
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                        Text("restante")
                            .font(.system(size: 12))
                            .foregroundStyle(Theme.textSecondary)
                    }
                    .transition(.opacity.combined(with: .offset(y: 10)))
                } else {
                    hint
                        .transition(.opacity)
                }
            }
            .frame(height: 56, alignment: .top)
        }
    }

    @ViewBuilder
    private var hint: some View {
        if viewModel.isProcessing {
            hintText("Empezando…")
        } else if viewModel.allSitesToBlock.isEmpty {
            hintText("Elige un sitio en Sitios")
        } else if holding {
            hintText("Sigue manteniendo…")
        } else {
            HStack(spacing: 6) {
                HoldIcon()
                hintText("Mantén para empezar")
            }
        }
    }

    private func hintText(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(Theme.mist)
            .lineLimit(1)
    }

    // MARK: - Idle

    private var durationBinding: Binding<Int> {
        Binding(get: { currentMinutes },
                set: { viewModel.hours = $0 / 60; viewModel.minutes = $0 % 60 })
    }

    private var idleColumn: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("¿Cuánto tiempo?")
                .font(Theme.display(22, .bold))
                .foregroundStyle(Theme.foreground)
                .accessibilityAddTraits(.isHeader)

            if viewModel.isWaitingForDaemonCleanup {
                waitingBanner
            } else if viewModel.needsRecoveryCleanup {
                recoveryBanner
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(TimeFormatterBridge.short(currentMinutes))
                    .font(Theme.display(36, .heavy))
                    .monospacedDigit()
                    .chrome()
                    .lineLimit(1)
                    .accessibilityHidden(true)
                DurationRuler(minutes: durationBinding, enabled: !viewModel.isProcessing)
            }

            TimelineView(.everyMinute) { context in
                HStack(spacing: 12) {
                    MetaLabel("globe", TimeFormatterBridge.sites(viewModel.allSitesToBlock.count))
                    MetaLabel("clock", "Hasta \(TimeFormatterBridge.clock(context.date.addingTimeInterval(viewModel.totalDurationSeconds)))")
                    MetaLabel("lock", "Estricto")
                }
            }

            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.system(size: 12))
                    .foregroundColor(Theme.danger)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .transition(.opacity)
    }

    private var waitingBanner: some View {
        Panel(padding: 10) {
            HStack(spacing: 8) {
                ProgressView().controlSize(.small)
                Text("Terminando la limpieza…")
                    .font(.system(size: 12))
                    .foregroundColor(Theme.textSecondary)
            }
        }
    }

    private var recoveryBanner: some View {
        Panel(padding: 10, stroke: Theme.danger.opacity(0.6)) {
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Theme.danger)
                Text("Quedó un bloqueo sin limpiar")
                    .font(.system(size: 12))
                    .foregroundColor(Theme.foreground)
                    .lineLimit(2)
                    .help("/etc/hosts aún tiene entradas de un bloqueo anterior. Algunos sitios pueden seguir sin abrir.")
                Spacer(minLength: 4)
                Button("Limpiar") { viewModel.runRecoveryCleanup() }
                    .buttonStyle(OutlineButtonStyle(tint: Theme.danger))
                    .disabled(viewModel.isProcessing)
            }
        }
    }

    // MARK: - Active

    private var activeColumn: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Todo puede esperar.")
                .font(Theme.display(22, .bold))
                .foregroundStyle(Theme.foreground)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            if let config = viewModel.config {
                HStack(spacing: 12) {
                    MetaLabel("lock", "Estricto")
                    MetaLabel("clock", "Hasta \(viewModel.endTimeFormatted)")
                    MetaLabel("globe", TimeFormatterBridge.sites(config.sites.count))
                }
                FlowLayout(spacing: 6, runSpacing: 6) {
                    ForEach(config.sites, id: \.self) { site in
                        DomainPill(domain: site, emphasized: true)
                    }
                }
            }
        }
        .transition(.opacity.combined(with: .offset(y: 12)))
    }
}

/// "Hold" mark: a small ring inside a dashed ring (24-pt grid, like the design).
struct HoldIcon: View {
    var color: Color = Theme.mist
    var size: CGFloat = 14

    var body: some View {
        let s = size / 24
        ZStack {
            Circle().stroke(color, lineWidth: 1.8 * s * 1.6)
                .frame(width: 6 * s, height: 6 * s)
            Circle().stroke(color, style: StrokeStyle(lineWidth: 1.8 * s * 1.6, dash: [3 * s, 3 * s]))
                .frame(width: 16 * s, height: 16 * s)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
