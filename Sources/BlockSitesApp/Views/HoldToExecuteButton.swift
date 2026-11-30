import SwiftUI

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
        .frame(height: 54)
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
