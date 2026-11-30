import SwiftUI
import NullModeCore

/// Duration chips (25 min · 1 h · 2 h · 4 h · Custom). Picking "Custom"
/// unfolds a panel with hour/minute steppers and "until HH:00" shortcuts.
struct DurationPicker: View {
    @EnvironmentObject var viewModel: BlockViewModel

    /// Same presets as the iPhone app, in minutes.
    static let presets = [25, 60, 120, 240]
    /// "Until" shortcuts: the duration runs until the next time the clock reads this hour.
    static let untilHours = [18, 20, 22]

    private var currentMinutes: Int { viewModel.hours * 60 + viewModel.minutes }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            FlowLayout(spacing: 8, runSpacing: 8) {
                ForEach(Self.presets, id: \.self) { mins in
                    chip(TimeFormatterBridge.short(mins),
                         selected: !viewModel.durationIsCustom && currentMinutes == mins) {
                        viewModel.durationIsCustom = false
                        viewModel.hours = mins / 60
                        viewModel.minutes = mins % 60
                    }
                }
                chip("Custom", selected: viewModel.durationIsCustom) {
                    viewModel.durationIsCustom = true
                }
            }

            if viewModel.durationIsCustom {
                customPanel
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.easeOut(duration: 0.3), value: viewModel.durationIsCustom)
    }

    private func chip(_ label: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            MetalChip(text: Text(label), selected: selected)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    // MARK: - Custom panel

    private var customPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 22) {
                stepper(value: "\(viewModel.hours) h", width: 74,
                        minusLabel: "Fewer hours", plusLabel: "More hours", by: 60)
                stepper(value: String(format: "%02d min", viewModel.minutes), width: 92,
                        minusLabel: "Fewer minutes", plusLabel: "More minutes", by: 5)
            }
            HStack(spacing: 10) {
                Text("or until:")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textSecondary)
                ForEach(Self.untilHours, id: \.self) { hour in
                    Button {
                        let mins = DurationMath.minutesUntil(hour: hour, from: Date())
                        viewModel.hours = min(DurationMath.maxHours, mins / 60)
                        viewModel.minutes = mins / 60 > DurationMath.maxHours ? 59 : mins % 60
                    } label: {
                        Text(String(format: "until %02d:00", hour))
                            .font(Theme.mono(12))
                            .foregroundStyle(Theme.mist)
                            .padding(.horizontal, 12)
                            .frame(height: 30)
                            .background(Capsule().fill(Theme.surfaceRaised))
                            .overlay(Capsule().stroke(Theme.borderStrong))
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.containerRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Theme.containerRadius, style: .continuous).stroke(Theme.borderStrong))
    }

    private func stepper(value: String, width: CGFloat, minusLabel: String, plusLabel: String, by step: Int) -> some View {
        HStack(spacing: 10) {
            stepButton("minus", label: minusLabel) { apply(-step) }
            Text(value)
                .font(Theme.display(22, .bold))
                .monospacedDigit()
                .foregroundStyle(Theme.foreground)
                .frame(minWidth: width)
            stepButton("plus", label: plusLabel) { apply(step) }
        }
    }

    private func apply(_ delta: Int) {
        let next = DurationMath.step(hours: viewModel.hours, minutes: viewModel.minutes, by: delta)
        viewModel.hours = next.hours
        viewModel.minutes = next.minutes
    }

    private func stepButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(Theme.mist)
                .frame(width: 30, height: 30)
                .background(Circle().fill(Theme.surfaceRaised))
                .overlay(Circle().stroke(Theme.borderStrong))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
    }
}
