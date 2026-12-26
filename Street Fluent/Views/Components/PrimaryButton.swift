import SwiftUI

/// The yellow main-action button: "Resume >", "Watch >", later "Start Session".
struct PrimaryButton: View {
    let title: String
    var systemImage = "chevron.right"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 24) {
                Text(title).font(.title3.weight(.semibold))
                Image(systemName: systemImage).font(.subheadline)
            }
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(Color.accentColor, in: .rect(cornerRadius: 20))
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    PrimaryButton(title: "Resume") {}
        .padding()
}
