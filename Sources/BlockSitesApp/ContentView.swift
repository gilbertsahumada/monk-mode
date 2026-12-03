import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: BlockViewModel
    @State private var launched = false
    @StateObject private var light = MetalLight()
    @Environment(\.openWindow) private var openWindow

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
        .onAppear {
            FloatingWidgetController.shared.attach(viewModel) {
                openWindow(id: NullModeApp.mainWindowID)
                NSApp.activate(ignoringOtherApps: true)
            }
        }
    }
}
