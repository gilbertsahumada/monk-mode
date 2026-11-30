import SwiftUI

/// Short launch splash: the brushed-steel ∅ disc and chrome wordmark fade in, hold
/// briefly, then hand over to the main UI. Purely cosmetic — the real init
/// work happens in `BlockViewModel.init`, which is near-instant.
struct SplashView: View {
    let onFinished: () -> Void

    @State private var shown = false

    private let hold: TimeInterval = 0.9

    var body: some View {
        ZStack {
            NullBackground()

            VStack(spacing: 26) {
                BrushedDisc(size: 150) {
                    NullGlyph()
                        .stroke(Theme.engraved, style: StrokeStyle(lineWidth: 2.6, lineCap: .round))
                        .frame(width: 78, height: 78)
                        .shadow(color: .white.opacity(0.7), radius: 0, y: 1)
                }
                Wordmark(font: Theme.display(18, .bold), tracking: 4)
            }
            .opacity(shown ? 1 : 0)
            .scaleEffect(shown ? 1 : 0.96)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.45)) { shown = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + hold) {
                onFinished()
            }
        }
    }
}
