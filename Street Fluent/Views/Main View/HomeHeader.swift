import SwiftUI

/// Top row of Home: language on the left, streak and profile on the right.
struct HomeHeader: View {
    let streak: Int

    var body: some View {
        HStack(spacing: 16) {
            LanguagePickerButton(settings: AppSettings.shared)
            Spacer()
            StreakBadge(count: streak)
            ProfileButton()
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 8)
    }
}

/// Flame + number of days. Gray at 0, yellow once a streak starts.
struct StreakBadge: View {
    let count: Int

    private var backgroundColor: Color {
        count > 0 ? Color.accentColor.opacity(0.3) : Color.primary.opacity(0.1)
    }

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "flame")
            Text("\(count)").fontWeight(.bold)
        }
        .font(.subheadline)
        .foregroundStyle(Color.accentColor)
        .padding(.horizontal, 14)
        .frame(minWidth: 73, minHeight: 40)
        .background(backgroundColor, in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(AppStrings.streakLabel(count))
    }
}

#Preview {
    VStack {
        HomeHeader(streak: 12)
        HomeHeader(streak: 0)
    }
}
