import SwiftUI

/// Short launch splash: the chrome ∅ mark and wordmark fade in, hold
/// briefly, then hand over to the main UI. Purely cosmetic — the real init
/// work happens in `BlockViewModel.init`, which is near-instant.
struct SplashView: View {
    let onFinished: () -> Void

    @State private var shown = false

    private let hold: TimeInterval = 0.9

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            VStack(spacing: 18) {
                NullLogo(size: 88)
                Wordmark(size: 20)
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
