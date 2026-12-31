import SwiftUI

// Small looks and helpers used on many screens.

extension Color {
    /// The yellow from the AccentColor asset.
    /// `Color.accentColor` follows `.tint(...)`, and RootTabView tints everything
    /// `.primary`, so buttons turned black. Reading the asset by name avoids that.
    static let appAccent = Color("AccentColor")

    /// Card outline on the streaming screen: black in light mode,
    /// a soft white in dark mode where black would disappear.
    static let outline = Color(UIColor {
        $0.userInterfaceStyle == .dark ? UIColor.white.withAlphaComponent(0.25) : .black
    })

    /// Olive tint of a writing tool that is switched on.
    static let toolOn = Color(red: 0.70, green: 0.67, blue: 0.53)

    /// Green of the sentences already played in the progress bar.
    static let segmentDone = Color(red: 0.67, green: 0.78, blue: 0.59)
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

/// Segmented pill toggle: the selected mode gets a dark capsule. Used by the
/// Vocabulary tab and the streaming screen. `Mode` is whatever enum you pass in.
struct ModeToggle<Mode: Hashable>: View {
    let modes: [Mode]
    @Binding var selected: Mode
    let title: (Mode) -> String
    var icon: ((Mode) -> String)? = nil      // SF Symbol name, optional
    var unselectedColor: Color = .primary
    var fillsWidth = false   // true: the modes share the whole width equally

    var body: some View {
        HStack(spacing: 0) {
            ForEach(modes, id: \.self) { mode in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { selected = mode }
                } label: {
                    HStack(spacing: 4) {
                        if let icon { Image(systemName: icon(mode)) }
                        Text(title(mode))
                    }
                    .font(.subheadline.weight(selected == mode ? .semibold : .regular))
                    .foregroundStyle(selected == mode ? .white : unselectedColor)
                    .padding(.horizontal, icon == nil ? 20 : 14)
                    .padding(.vertical, 8)
                    .frame(maxWidth: fillsWidth ? .infinity : nil)
                    .background {
                        if selected == mode {
                            Capsule().fill(Color.slate)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected == mode ? .isSelected : [])
            }
        }
        .padding(4)
        .background(Color(.systemGray6), in: Capsule())
    }
}
