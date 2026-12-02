import SwiftUI
import ServiceManagement

/// Keys for user preferences stored in UserDefaults.
enum AppSettings {
    static let showMenuBarIconKey = "showMenuBarIcon"
}

/// "Settings" pane. Only settings the app actually supports:
/// - Menu bar icon (MenuBarExtra on/off).
/// - Open at login (SMAppService.mainApp).
/// - DNS-over-HTTPS blocking is always part of a lockdown, so it is shown
///   as information, not as a switch.
/// There is no "notify when it ends" setting: the app sends no notifications.
struct SettingsPane: View {
    @EnvironmentObject var viewModel: BlockViewModel
    @AppStorage(AppSettings.showMenuBarIconKey) private var showMenuBarIcon = true
    @State private var openAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginError: String?
    @State private var showUninstallConfirm = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                PaneTitle("Settings")

                VStack(spacing: 0) {
                    row {
                        Toggle(isOn: $showMenuBarIcon) {
                            labels("Menu bar icon", "Shows the time left next to ∅ during a lockdown.")
                        }
                        .toggleStyle(MetalToggleStyle())
                    }
                    divider
                    row {
                        VStack(alignment: .leading, spacing: 6) {
                            Toggle(isOn: Binding(get: { openAtLogin }, set: setOpenAtLogin)) {
                                labels("Open at login", "Starts Null Mode when you log in to your Mac.")
                            }
                            .toggleStyle(MetalToggleStyle())
                            if let loginError {
                                Text(loginError)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundStyle(Theme.danger)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    divider
                    row {
                        HStack(spacing: 12) {
                            labels("Block DNS over HTTPS", "Stops browsers from slipping past the block through encrypted DNS. Part of every lockdown.")
                            Spacer(minLength: 8)
                            Text("ALWAYS ON")
                                .font(.system(size: 10, weight: .semibold))
                                .tracking(1.4)
                                .foregroundStyle(Theme.mist)
                                .padding(.horizontal, 10)
                                .frame(height: 24)
                                .overlay(Capsule().stroke(Theme.borderStrong))
                        }
                    }
                }
                .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.containerRadius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Theme.containerRadius, style: .continuous).stroke(Theme.border))
                .frame(maxWidth: 560)

                uninstall
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .onAppear { openAtLogin = SMAppService.mainApp.status == .enabled }
    }

    private func setOpenAtLogin(_ on: Bool) {
        do {
            if on {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            loginError = nil
        } catch {
            loginError = "Couldn't change this: \(error.localizedDescription)"
        }
        openAtLogin = SMAppService.mainApp.status == .enabled
    }

    private func row<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
    }

    private var divider: some View {
        Rectangle().fill(Color(hex: 0x1C1F23)).frame(height: 1)
    }

    private func labels(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 14))
                .foregroundStyle(Theme.foreground)
            Text(detail)
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var uninstall: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button("Uninstall Null Mode…") { showUninstallConfirm = true }
                .buttonStyle(OutlineButtonStyle(tint: Theme.textSecondary))
                .disabled(viewModel.isProcessing || viewModel.isBlocking)
            Text(viewModel.isBlocking
                 ? "Available when the current lockdown ends."
                 : "Removes the enforcer daemon, hosts entries and firewall rules.")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textTertiary)
        }
        .alert("Uninstall Null Mode?", isPresented: $showUninstallConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Uninstall", role: .destructive) { viewModel.runUninstall() }
        } message: {
            Text("Removes the enforcer daemon, hosts entries, pf anchor, and /Library/Application Support/NullMode. Drag the app to the Trash afterwards to finish.")
        }
    }
}
