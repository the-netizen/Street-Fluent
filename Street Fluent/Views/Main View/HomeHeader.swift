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

/// Flame + number of days. Looks disabled at 0, yellow once a streak starts.
struct StreakBadge: View {
    let count: Int

    private var hasStreak: Bool { count > 0 }

    // grey on grey reads as "not active yet", and adapts to light/dark mode
    private var textColor: Color {
        hasStreak ? Color.appAccent : Color.secondary
    }

    private var backgroundColor: Color {
        hasStreak ? Color.appAccent.opacity(0.3) : Color(.systemGray6)
    }

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "flame")
            Text("\(count)").fontWeight(.bold)
        }
        .font(.subheadline)
        .foregroundStyle(textColor)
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
