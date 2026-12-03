import SwiftUI

enum SidebarTab: String, CaseIterable, Identifiable {
    case session, sites, progress, settings
    var id: String { rawValue }

    var title: String {
        switch self {
        case .session: return "Sesión"
        case .sites: return "Sitios"
        case .progress: return "Progreso"
        case .settings: return "Ajustes"
        }
    }
}

/// Main window (v8 · compacta): a 170-pt sidebar (wordmark, sections,
/// status) and the selected pane. The pane keeps the size it has in the
/// default 820×540 window and stays centered when the window is larger.
struct MainWindowView: View {
    @EnvironmentObject var viewModel: BlockViewModel
    @State private var tab: SidebarTab = .session

    /// Pane area of the default window: 820 − 170 sidebar, 540 tall.
    static let paneMaxSize = CGSize(width: 650, height: 540)

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            ZStack {
                pane(for: tab)
                    .id(tab)
                    .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 6)), removal: .opacity))
            }
            .padding(.top, 26)
            .padding(.horizontal, 22)
            .padding(.bottom, 16)
            .frame(maxWidth: Self.paneMaxSize.width, maxHeight: Self.paneMaxSize.height)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .animation(.easeOut(duration: 0.2), value: tab)
        }
    }

    @ViewBuilder
    private func pane(for tab: SidebarTab) -> some View {
        switch tab {
        case .session: SessionPane()
        case .sites: SitesPane()
        case .progress: ProgressPane()
        case .settings: SettingsPane()
        }
    }

    // MARK: - Sidebar

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 12) {
            Wordmark(font: Theme.display(12, .bold), tracking: 2.6)
                .padding(.horizontal, 10)
                .padding(.top, 36) // clears the window's traffic lights

            VStack(spacing: 2) {
                ForEach(SidebarTab.allCases) { item in
                    navButton(item)
                }
            }

            Spacer()

            statusCard
        }
        .padding(.horizontal, 10)
        .padding(.bottom, 12)
        .frame(width: 170)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color(hex: 0x0B0C0E).ignoresSafeArea())
        .overlay(alignment: .trailing) {
            Rectangle().fill(Color(hex: 0x1C1F23)).frame(width: 1).ignoresSafeArea()
        }
    }

    private func navButton(_ item: SidebarTab) -> some View {
        let selected = tab == item
        return Button { tab = item } label: {
            HStack(spacing: 8) {
                icon(item)
                    .frame(width: 16)
                Text(item.title)
                    .font(.system(size: 13, weight: .medium))
                Spacer(minLength: 0)
            }
            .foregroundStyle(selected ? Theme.foreground : Theme.textSecondary)
            .padding(.horizontal, 10)
            .frame(height: 30)
            .background(Capsule().fill(selected ? Theme.tile : Color.clear))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    @ViewBuilder
    private func icon(_ item: SidebarTab) -> some View {
        switch item {
        case .session:
            NullGlyph()
                .stroke(style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                .frame(width: 16, height: 16)
        case .sites:
            Image(systemName: "globe").font(.system(size: 12, weight: .medium))
        case .progress:
            Image(systemName: "chart.bar.fill").font(.system(size: 11, weight: .medium))
        case .settings:
            Image(systemName: "gearshape").font(.system(size: 12, weight: .medium))
        }
    }

    private var statusCard: some View {
        Group {
            if viewModel.isBlocking {
                MetaLabel("lock", "Hasta \(viewModel.endTimeFormatted)", color: Theme.mist)
            } else {
                MetaLabel("globe", TimeFormatterBridge.sites(viewModel.allSitesToBlock.count), color: Theme.mist)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.containerRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Theme.containerRadius, style: .continuous).stroke(Theme.border))
    }
}
