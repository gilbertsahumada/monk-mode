import SwiftUI

enum SidebarTab: String, CaseIterable, Identifiable {
    case session, sites, progress, settings
    var id: String { rawValue }

    var title: String {
        switch self {
        case .session: return "Session"
        case .sites: return "Sites"
        case .progress: return "Progress"
        case .settings: return "Settings"
        }
    }
}

/// Main window: a fixed sidebar (wordmark, sections, status card) and the
/// selected pane.
struct MainWindowView: View {
    @EnvironmentObject var viewModel: BlockViewModel
    @State private var tab: SidebarTab = .session

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            ZStack {
                pane(for: tab)
                    .id(tab)
                    .transition(.asymmetric(insertion: .opacity.combined(with: .offset(y: 8)), removal: .opacity))
            }
            .padding(.horizontal, 40)
            .padding(.vertical, 36)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .animation(.easeOut(duration: 0.25), value: tab)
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
        VStack(alignment: .leading, spacing: 18) {
            Wordmark(font: Theme.display(14, .bold), tracking: 3)
                .padding(.horizontal, 8)
                .padding(.top, 34) // clears the window's traffic lights

            VStack(spacing: 4) {
                ForEach(SidebarTab.allCases) { item in
                    navButton(item)
                }
            }

            Spacer()

            statusCard
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 16)
        .frame(width: 232)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color(hex: 0x0B0C0E).ignoresSafeArea())
        .overlay(alignment: .trailing) {
            Rectangle().fill(Color(hex: 0x1C1F23)).frame(width: 1).ignoresSafeArea()
        }
    }

    private func navButton(_ item: SidebarTab) -> some View {
        let selected = tab == item
        return Button { tab = item } label: {
            HStack(spacing: 10) {
                icon(item)
                    .frame(width: 18)
                Text(item.title)
                    .font(.system(size: 14, weight: .medium))
                Spacer()
            }
            .foregroundStyle(selected ? Theme.foreground : Theme.textSecondary)
            .padding(.horizontal, 12)
            .frame(height: 36)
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
                .frame(width: 18, height: 18)
        case .sites:
            Image(systemName: "globe").font(.system(size: 13, weight: .medium))
        case .progress:
            Image(systemName: "chart.bar.fill").font(.system(size: 12, weight: .medium))
        case .settings:
            Image(systemName: "gearshape").font(.system(size: 13, weight: .medium))
        }
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(viewModel.isBlocking ? "LOCKDOWN ACTIVE" : "READY")
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.5)
                .foregroundStyle(Theme.textTertiary)
            Text(viewModel.isBlocking
                 ? "Lifts at \(viewModel.endTimeFormatted)"
                 : "\(TimeFormatterBridge.sites(viewModel.allSitesToBlock.count)) selected")
                .font(.system(size: 13))
                .foregroundStyle(Theme.mist)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.containerRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Theme.containerRadius, style: .continuous).stroke(Theme.border))
        .accessibilityElement(children: .combine)
    }
}
