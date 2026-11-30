import SwiftUI

/// "Sites" pane: popular sites with switches, plus custom domains.
struct SitesPane: View {
    @EnvironmentObject var viewModel: BlockViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                PaneTitle("Sites")
                Text("Blocked in Safari, Chrome and every other browser, subdomains included.")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.textSecondary)
                    .padding(.top, 8)

                if viewModel.isBlocking {
                    Text("A lockdown is running. Changes here apply to your next one.")
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textTertiary)
                        .padding(.top, 6)
                }

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                          spacing: 10) {
                    ForEach(PopularSite.allSites) { site in
                        siteRow(site)
                    }
                }
                .padding(.top, 22)

                customDomains
                    .padding(.top, 22)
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
            HStack(spacing: 12) {
                BrandIcon(brand: site.brandIcon, fallback: site.fallbackSymbol, size: 16)
                    .foregroundStyle(Theme.foreground)
                    .frame(width: 34, height: 34)
                    .background(Theme.tile, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Theme.borderStrong))
                VStack(alignment: .leading, spacing: 1) {
                    Text(site.name)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Theme.foreground)
                    Text(site.domain)
                        .font(Theme.mono(11))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
        }
        .toggleStyle(MetalToggleStyle())
        .accessibilityLabel(Text("Block \(site.name)"))
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.containerRadius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Theme.containerRadius, style: .continuous).stroke(Theme.border))
    }

    private var trimmedPending: String {
        viewModel.pendingDomainInput.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var customDomains: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(text: "Other sites")
            HStack(spacing: 10) {
                TextField("", text: $viewModel.pendingDomainInput,
                          prompt: Text("e.g. news.ycombinator.com").foregroundColor(Theme.textTertiary))
                    .textFieldStyle(.plain)
                    .font(Theme.mono(13))
                    .foregroundColor(Theme.foreground)
                    .tint(Theme.silver)
                    .onSubmit { viewModel.commitPendingDomain() }
                    .padding(.horizontal, 16)
                    .frame(height: 40)
                    .background(Capsule().fill(Theme.surface))
                    .overlay(Capsule().stroke(Theme.borderStrong))
                    .accessibilityLabel(Text("Add site"))
                Button("Add") { viewModel.commitPendingDomain() }
                    .buttonStyle(TitaniumButtonStyle(height: 40))
                    .frame(width: 88)
                    .disabled(trimmedPending.isEmpty)
                    .opacity(trimmedPending.isEmpty ? 0.55 : 1)
            }
            .frame(maxWidth: 520)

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

/// Large pane heading (SF Pro Expanded).
struct PaneTitle: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(Theme.display(30, .bold))
            .foregroundStyle(Theme.foreground)
            .accessibilityAddTraits(.isHeader)
    }
}
