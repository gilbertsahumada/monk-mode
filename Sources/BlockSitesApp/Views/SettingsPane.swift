import SwiftUI
import ServiceManagement

/// Keys for user preferences stored in UserDefaults.
enum AppSettings {
    static let showMenuBarIconKey = "showMenuBarIcon"
    static let showFloatingWidgetKey = "showFloatingWidget"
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
    @AppStorage(AppSettings.showFloatingWidgetKey) private var showFloatingWidget = true
    @State private var openAtLogin = SMAppService.mainApp.status == .enabled
    @State private var loginError: String?
    @State private var showUninstallConfirm = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                PaneTitle("Ajustes")

                VStack(spacing: 0) {
                    row {
                        Toggle(isOn: $showMenuBarIcon) {
                            label("menubar.rectangle", "Tiempo en la barra de menú")
                        }
                        .toggleStyle(MetalToggleStyle())
                        .help("Muestra el tiempo restante junto a ∅ durante una sesión.")
                    }
                    divider
                    row {
                        Toggle(isOn: $showFloatingWidget) {
                            label(FloatingWidgetIcon().stroke(Theme.mist, style: StrokeStyle(lineWidth: 1.05, lineCap: .round, lineJoin: .round))
                                    .frame(width: 16, height: 16),
                                  "Widget flotante")
                        }
                        .toggleStyle(MetalToggleStyle())
                        .help("Muestra el tiempo restante en el borde de la pantalla durante una sesión.")
                    }
                    divider
                    row {
                        Toggle(isOn: Binding(get: { openAtLogin }, set: setOpenAtLogin)) {
                            label("power", "Abrir al iniciar sesión")
                        }
                        .toggleStyle(MetalToggleStyle())
                    }
                    divider
                    row {
                        HStack(spacing: 10) {
                            label("checkmark.shield", "Bloquear DNS cifrado")
                            Spacer(minLength: 8)
                            MetaLabel("lock", "Siempre")
                        }
                        .help("Impide que los navegadores esquiven el bloqueo con DNS cifrado. Forma parte de cada sesión.")
                    }
                }
                .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.containerRadius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Theme.containerRadius, style: .continuous).stroke(Theme.border))
                .frame(maxWidth: 460)

                if let loginError {
                    Text(loginError)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.danger)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: 460, alignment: .leading)
                }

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
            loginError = "No se pudo cambiar: \(error.localizedDescription)"
        }
        openAtLogin = SMAppService.mainApp.status == .enabled
    }

    private func row<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .padding(.leading, 6)
            .padding(.trailing, 12)
            .frame(height: 36)
    }

    private var divider: some View {
        Rectangle().fill(Color(hex: 0x1C1F23)).frame(height: 1)
    }

    private func label(_ symbol: String, _ title: String) -> some View {
        label(Image(systemName: symbol)
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(Theme.mist),
              title)
    }

    private func label<Icon: View>(_ icon: Icon, _ title: String) -> some View {
        HStack(spacing: 10) {
            IconSlot { icon }
            Text(title)
                .font(.system(size: 13))
                .foregroundStyle(Theme.foreground)
                .lineLimit(1)
        }
    }

    private var uninstall: some View {
        Button { showUninstallConfirm = true } label: {
            HStack(spacing: 6) {
                Image(systemName: "trash")
                    .font(.system(size: 11, weight: .medium))
                Text("Desinstalar…")
                    .font(.system(size: 12, weight: .medium))
            }
        }
        .buttonStyle(OutlineButtonStyle(tint: Theme.textSecondary))
        .disabled(viewModel.isProcessing || viewModel.isBlocking)
        .help(viewModel.isBlocking
              ? "Disponible cuando termine la sesión."
              : "Quita el servicio, las entradas de hosts y las reglas del cortafuegos.")
        .alert("¿Desinstalar Null Mode?", isPresented: $showUninstallConfirm) {
            Button("Cancelar", role: .cancel) {}
            Button("Desinstalar", role: .destructive) { viewModel.runUninstall() }
        } message: {
            Text("Quita el servicio, las entradas de hosts, el ancla de pf y /Library/Application Support/NullMode. Después arrastra la app a la Papelera.")
        }
    }
}

/// "Widget flotante" icon: a window with a small pill on its right side (24-pt grid).
struct FloatingWidgetIcon: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 24
        func r(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> CGRect {
            CGRect(x: rect.minX + x * s, y: rect.minY + y * s, width: w * s, height: h * s)
        }
        var p = Path()
        p.addRoundedRect(in: r(3, 5, 18, 14), cornerSize: CGSize(width: 2.5 * s, height: 2.5 * s))
        p.addRoundedRect(in: r(13, 9, 5, 3), cornerSize: CGSize(width: 1.5 * s, height: 1.5 * s))
        return p
    }
}
