import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: BlockViewModel
    @State private var launched = false
    @StateObject private var light = MetalLight()

    var body: some View {
        ZStack {
            NullBackground()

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
        .trackMetalLight(light)
        .frame(minWidth: 560, minHeight: 680)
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
