import SwiftUI
import AppKit

@main
struct NullModeApp: App {
    static let mainWindowID = "main"

    @StateObject private var viewModel = BlockViewModel()
    @AppStorage(AppSettings.showMenuBarIconKey) private var showMenuBarIcon = true

    init() {
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    var body: some Scene {
        Window("Null Mode", id: Self.mainWindowID) {
            ContentView()
                .environmentObject(viewModel)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1120, height: 720)
        .windowResizability(.contentMinSize)

        MenuBarExtra(isInserted: $showMenuBarIcon) {
            MenuBarPanel()
                .environmentObject(viewModel)
        } label: {
            MenuBarLabel(viewModel: viewModel)
        }
        .menuBarExtraStyle(.window)
    }
}
