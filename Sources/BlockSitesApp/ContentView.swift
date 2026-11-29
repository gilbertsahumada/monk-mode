import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: BlockViewModel
    @State private var launched = false

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            if launched {
                mainUI
                    .transition(.opacity)
            } else {
                SplashView {
                    withAnimation(.easeOut(duration: 0.35)) {
                        launched = true
                    }
                }
                .transition(.opacity)
            }
        }
        .frame(minWidth: 560, minHeight: 640)
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var mainUI: some View {
        if viewModel.isBlocking {
            ActiveBlockView()
        } else {
            SetupView()
        }
    }
}
