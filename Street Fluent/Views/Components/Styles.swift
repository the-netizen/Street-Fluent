import SwiftUI

// Small looks and helpers used on many screens.

extension Color {
    /// The yellow from the AccentColor asset.
    /// `Color.accentColor` follows `.tint(...)`, and RootTabView tints everything
    /// `.primary`, so buttons turned black. Reading the asset by name avoids that.
    static let appAccent = Color("AccentColor")
}

extension Animation {
    /// The spring that slides the next flashcard into place.
    static let cardSlide = Animation.spring(response: 0.45, dampingFraction: 0.82)
}

extension View {
    /// Stops content stretching edge to edge on iPad: caps the width and centres it.
    /// On iPhone the screen is narrower than the cap, so nothing changes.
    func readableWidth(_ maxWidth: CGFloat = 700) -> some View {
        frame(maxWidth: maxWidth)
            .frame(maxWidth: .infinity)
    }

    /// Rounded background and border of a flashcard.
    func cardSurface(_ fill: Color = .cardFront,
                     border: Color = Color(.label).opacity(0.15),
                     lineWidth: CGFloat = 1.5) -> some View {
        background(fill, in: .rect(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(border, lineWidth: lineWidth))
    }
}
