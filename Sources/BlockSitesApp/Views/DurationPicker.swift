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
                    // Start from zero so a typed "1" in minutes means 1 minute,
                    // not 1 h 1 min carried over from the previous preset.
                    guard !viewModel.durationIsCustom else { return }
                    viewModel.durationIsCustom = true
                    viewModel.hours = 0
                    viewModel.minutes = 0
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
                stepper(value: hoursBinding, unit: "h", fieldLabel: "Hours",
                        minusLabel: "Fewer hours", plusLabel: "More hours", by: 60)
                stepper(value: minutesBinding, unit: "min", fieldLabel: "Minutes",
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

    /// Typed values are clamped: hours 0...23, minutes 0...59.
    private var hoursBinding: Binding<Int> {
        Binding(get: { viewModel.hours },
                set: { viewModel.hours = min(DurationMath.maxHours, max(0, $0)) })
    }

    private var minutesBinding: Binding<Int> {
        Binding(get: { viewModel.minutes },
                set: { viewModel.minutes = min(59, max(0, $0)) })
    }

    private func stepper(value: Binding<Int>, unit: String, fieldLabel: String,
                         minusLabel: String, plusLabel: String, by step: Int) -> some View {
        HStack(spacing: 10) {
            stepButton("minus", label: minusLabel) { apply(-step) }
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                LiveIntField(value: value)
                    .font(Theme.display(22, .bold))
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
                    .foregroundStyle(Theme.foreground)
                    .tint(Theme.silver)
                    .frame(width: 44)
                    .accessibilityLabel(Text(fieldLabel))
                Text(unit)
                    .font(Theme.display(22, .bold))
                    .foregroundStyle(Theme.foreground)
            }
            .padding(.horizontal, 10)
            .frame(height: 36)
            .background(Capsule().fill(Theme.surfaceRaised))
            .overlay(Capsule().stroke(Theme.borderStrong))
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

/// Number field that applies each keystroke immediately (a value-bound
/// TextField only commits on Return or focus loss, so typing "1" and then
/// holding the disc would start with the previous value). Non-digits are
/// dropped; an empty field counts as 0. Stepper changes flow back in.
private struct LiveIntField: View {
    @Binding var value: Int
    @State private var text = ""

    var body: some View {
        TextField("", text: $text)
            .textFieldStyle(.plain)
            .onAppear { text = String(value) }
            .onChange(of: text) { new in
                let digits = String(new.filter(\.isNumber).prefix(2))
                if digits != new { text = digits; return }
                value = Int(digits) ?? 0
            }
            .onChange(of: value) { new in
                if Int(text) ?? 0 != new { text = String(new) }
            }
    }
}
