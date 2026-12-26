import SwiftUI

/// Reusable "are you sure?" popup in Street Fluent's style:
/// dimmed backdrop, rounded card, a calm "keep" button and a red destructive one.
struct ConfirmationPopup: View {
    let title: String
    let message: String
    let confirmTitle: String
    let cancelTitle: String
    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.35)
                .ignoresSafeArea()
                .onTapGesture(perform: onCancel)

            VStack(spacing: 12) {
                Image(systemName: "bookmark.slash")
                    .font(.title)
                    .foregroundStyle(Color(.label))

                Text(title)
                    .font(.headline)
                    .multilineTextAlignment(.center)

                Text(message)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                HStack(spacing: 10) {
                    popupButton(cancelTitle, fill: Color.jeans, text: Color(.label), action: onCancel)
                    popupButton(confirmTitle, fill: .red, text: .white, action: onConfirm)
                }
                .padding(.top, 4)
            }
            .padding(20)
            .frame(maxWidth: 300)
            .background(Color.cardFront, in: .rect(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.primary.opacity(0.15), lineWidth: 1))
            .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
            .padding(24)
        }
        .accessibilityAddTraits(.isModal)
    }

    private func popupButton(_ title: String, fill: Color, text: Color,
                             action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(text)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(fill, in: .rect(cornerRadius: 12))
        }
    }
}

#Preview {
    ConfirmationPopup(title: "Remove from bookmarks?",
                      message: "This word will also leave your flashcards.",
                      confirmTitle: "Remove", cancelTitle: "Keep",
                      onConfirm: {}, onCancel: {})
}
