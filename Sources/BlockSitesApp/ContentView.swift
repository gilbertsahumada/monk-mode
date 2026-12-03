import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: BlockViewModel
    @State private var launched = false
    @StateObject private var light = MetalLight()

    var body: some View {
        ZStack {
            NullBackground()

            if launched {
                MainWindowView()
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
        .frame(minWidth: 720, minHeight: 480)
        .preferredColorScheme(.dark)
    }
}
