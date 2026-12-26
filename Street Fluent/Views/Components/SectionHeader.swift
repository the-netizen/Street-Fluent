import SwiftUI

/// Bold title on the left, small counter on the right.
struct SectionHeader: View {
    let title: String
    let detail: String

    var body: some View {
        HStack {
            Text(title)
                .font(.title3.weight(.semibold))
                .accessibilityAddTraits(.isHeader)
            Spacer()
            Text(detail)
                .font(.system(.subheadline, design: .monospaced, weight: .semibold))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 27)
    }
}

#Preview {
    SectionHeader(title: "Daily review", detail: "0/7")
}
