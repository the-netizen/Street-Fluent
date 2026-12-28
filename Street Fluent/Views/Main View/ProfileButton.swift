import SwiftUI

/// Round button that opens the profile page.
struct ProfileButton: View {
    var body: some View {
        NavigationLink {
            ProfileView()
        } label: {
            Image(systemName: "person.fill")
                .font(.title3)
                .foregroundStyle(Color.primary)
                .frame(width: 44, height: 44)
                .background(Color(.tertiarySystemFill), in: .circle)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(AppStrings.profileTitle)
    }
}

/// Placeholder. The Figma "Profile" screen and app settings go here later.
struct ProfileView: View {
    var body: some View {
        ContentUnavailableView(
            AppStrings.profileComingSoon,
            systemImage: "person.crop.circle",
            description: Text(AppStrings.profilePlaceholder)
        )
        .navigationTitle(AppStrings.profileTitle)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack { ProfileButton() }
}
