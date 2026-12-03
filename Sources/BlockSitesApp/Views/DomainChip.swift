import SwiftUI

struct DomainChip: View {
    let domain: String
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            Text(domain)
                .font(Theme.mono(11, weight: .medium))
                .foregroundColor(Theme.foreground)
                .lineLimit(1)
                .truncationMode(.middle)
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(Theme.textSecondary)
                    .frame(width: 16, height: 16)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Quitar")
            .accessibilityLabel(Text("Quitar \(domain)"))
        }
        .padding(.leading, 10)
        .padding(.trailing, 4)
        .frame(height: 24)
        .background(Capsule().fill(Theme.surface))
        .overlay(Capsule().stroke(Theme.borderStrong, lineWidth: 1))
    }
}
