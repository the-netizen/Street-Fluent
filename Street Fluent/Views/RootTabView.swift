import SwiftUI
import SwiftData

/// The app's root screen: a tab bar with Home, Videos and Vocabulary.
///
/// Each tab gets its OWN NavigationStack. That way every tab remembers
/// its own back-history: if you open a video from the Videos tab, switch
/// to Home, then come back, you're still where you left off in Videos.
struct RootTabView: View {
    @State private var router = AppRouter()      // owns the selected tab
    private var repository = VideoRepository.shared

    var body: some View {
        // `selection` is bound to the router, so changing
        // router.selectedTab anywhere in the app switches the visible tab.
        TabView(selection: $router.selectedTab) {

            NavigationStack {
                HomeView()
            }
            .tabItem { Label("Home", systemImage: "house") }
            .tag(AppTab.home)

            NavigationStack {
                VideoBrowsing()   // redesigned in step 3
                    .navigationTitle("Videos")
            }
            .tabItem { Label("Videos", systemImage: "movieclapper") }
            .tag(AppTab.videos)

            NavigationStack {
                VocabularyView()   // placeholder until step 8
            }
            .tabItem { Label("Vocabulary", systemImage: "book.closed") }
            .tag(AppTab.vocabulary)
        }
        .tint(.primary)
        // Share the router with every view below this point.
        // Child views read it with: @Environment(AppRouter.self) private var router
        .environment(router)
        // Fetch videos once at the app level, so both Home and Videos
        // have data no matter which tab the user opens first.
        .task {
            await repository.fetchVideos()
        }
    }
}

#Preview {
    RootTabView()
        // in-memory DB so @Query views (flashcards, history) work in previews
        .modelContainer(for: [BookmarkedWords.self, StudyRecord.self,
                              VideoSession.self, VideoProgress.self],
                        inMemory: true)
}
