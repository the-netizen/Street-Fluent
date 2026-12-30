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

/// Tag showing a video's difficulty level. Used on the Home card and the Videos
/// grid card, and in its large size on the video description sheet.
struct DifficultyTag: View {
    let level: ProficiencyLevel
    var isLarge = false

    var body: some View {
        Text(AppStrings.levelName(level))
            .font(isLarge ? .subheadline : .caption2.weight(.medium))
            .foregroundStyle(Color.primary)
            .padding(.horizontal, 10)
            .padding(.vertical, isLarge ? 4 : 3)
            .background(Color.sage, in: .rect(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(.white.opacity(0.2), lineWidth: 0.5))
    }
}
