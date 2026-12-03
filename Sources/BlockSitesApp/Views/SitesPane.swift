import SwiftUI

/// "Sitios" pane (v8 · compacta): popular sites in three columns of 36-pt
/// rows with switches, plus custom domains.
struct SitesPane: View {
    @EnvironmentObject var viewModel: BlockViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                PaneTitle("Sitios") {
                    MetaLabel("checkmark.shield", "Todos los navegadores", color: Theme.textTertiary)
                        .help("Safari, Chrome y cualquier otro navegador, subdominios incluidos.")
                    if viewModel.isBlocking {
                        MetaLabel("clock", "Cambios para la próxima sesión", color: Theme.textTertiary)
                    }
                }

                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                    ForEach(PopularSite.allSites) { site in
                        siteRow(site)
                    }
                }

                customDomains
                    .padding(.top, 4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func siteRow(_ site: PopularSite) -> some View {
        let binding = Binding<Bool>(
            get: { viewModel.selectedSites.contains(site.domain) },
            set: { on in
                if on { viewModel.selectedSites.insert(site.domain) } else { viewModel.selectedSites.remove(site.domain) }
            }
        )
        return Toggle(isOn: binding) {
            HStack(spacing: 10) {
                IconSlot {
                    BrandIcon(brand: site.brandIcon, fallback: site.fallbackSymbol, size: 13)
                        .foregroundStyle(Theme.foreground)
                }
                Text(site.name)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.foreground)
                    .lineLimit(1)
            }
        }
        .toggleStyle(MetalToggleStyle())
        .accessibilityLabel(Text("Bloquear \(site.name)"))
        .help(site.domain)
        .padding(.leading, 5)
        .padding(.trailing, 10)
        .frame(height: 36)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.containerRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Theme.containerRadius, style: .continuous).stroke(Theme.border))
    }

    private var trimmedPending: String {
        viewModel.pendingDomainInput.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var customDomains: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(text: "Otros sitios")
            HStack(spacing: 8) {
                TextField("", text: $viewModel.pendingDomainInput,
                          prompt: Text("ej. news.ycombinator.com").foregroundColor(Theme.textTertiary))
                    .textFieldStyle(.plain)
                    .font(Theme.mono(12))
                    .foregroundColor(Theme.foreground)
                    .tint(Theme.silver)
                    .onSubmit { viewModel.commitPendingDomain() }
                    .padding(.horizontal, 12)
                    .frame(height: 30)
                    .background(Capsule().fill(Theme.surface))
                    .overlay(Capsule().stroke(Theme.borderStrong))
                    .accessibilityLabel(Text("Añadir sitio"))
                Button("Añadir") { viewModel.commitPendingDomain() }
                    .buttonStyle(TitaniumButtonStyle(height: 30))
                    .fixedSize()
                    .disabled(trimmedPending.isEmpty)
                    .opacity(trimmedPending.isEmpty ? 0.55 : 1)
            }
            .frame(maxWidth: 460)

            if let err = viewModel.pendingDomainError {
                Text(err)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(Theme.danger)
            }

            if !viewModel.customDomains.isEmpty {
                FlowLayout(spacing: 6, runSpacing: 6) {
                    ForEach(viewModel.customDomains, id: \.self) { domain in
                        DomainChip(domain: domain) { viewModel.removeCustomDomain(domain) }
                    }
                }
            }
        }
    }
}

/// Pane heading (SF Pro Expanded, 22 pt) with optional short meta next to it.
struct PaneTitle<Aside: View>: View {
    let text: String
    @ViewBuilder var aside: Aside

    init(_ text: String, @ViewBuilder aside: () -> Aside) {
        self.text = text
        self.aside = aside()
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(text)
                .font(Theme.display(22, .bold))
                .foregroundStyle(Theme.foreground)
                .accessibilityAddTraits(.isHeader)
            aside
        }
    }
}

extension PaneTitle where Aside == EmptyView {
    init(_ text: String) {
        self.init(text) { EmptyView() }
    }
}
