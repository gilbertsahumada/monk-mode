import SwiftUI

struct DomainChip: View {
    let domain: String
    let onRemove: () -> Void

    var body: some View {
        HStack(spacing: 6) {
            Text(domain)
                .font(Theme.domain)
                .foregroundColor(Theme.foreground)
                .lineLimit(1)
                .truncationMode(.middle)
            Button(action: onRemove) {
                Image(systemName: "xmark")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(Theme.textMuted)
                    .frame(width: 16, height: 16)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Remove \(domain)")
        }
        .padding(.leading, 10)
        .padding(.trailing, 4)
        .padding(.vertical, 4)
        .background(Capsule().fill(Theme.surface))
        .overlay(Capsule().stroke(Theme.border, lineWidth: Theme.hairline))
    }
}
