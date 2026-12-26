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
        .accessibilityLabel("Profile")
    }
}

/// Placeholder. The Figma "Profile" screen and app settings go here later.
struct ProfileView: View {
    var body: some View {
        ContentUnavailableView(
            "Profile is coming soon",
            systemImage: "person.crop.circle",
            description: Text("Your settings and achievements will live here.")
        )
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack { ProfileButton() }
}
