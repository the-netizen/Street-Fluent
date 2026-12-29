import SwiftUI
import SwiftData

/// Home tab. Tapping a video card shows VideoDescriptionSheet first,
/// then "Start Session" pushes the streaming view — same flow as the Videos tab.
struct HomeView: View {
    @State private var viewModel = HomeViewModel()
    @State private var selectedVideo: Video?        // triggers description sheet

    @Query private var progress: [VideoProgress]
    @Query private var sessions: [VideoSession]
    private var repository = VideoRepository.shared

    var body: some View {
        let history = StudyHistory(progress: progress, sessions: sessions)

        VStack(spacing: 0) {
            HomeHeader(streak: history.currentStreak())
                .readableWidth()

            ScrollView {
                VStack(spacing: 24) {
                    WeeklyCalendarView(viewModel: viewModel, studyDays: history.studyDays)

                    HomeVideoSection(
                        data: viewModel.videoSection(progress: progress, history: history),
                        isLoading: repository.isLoading,
                        errorMessage: repository.errorMessage,
                        onRetry: { Task { await repository.fetchVideos() } },
                        onSelect: { item in
                            selectedVideo = repository.video(for: item.id)
                        }
                    )

                    FlashcardView()
                }
                .padding(.vertical, 16)
                .readableWidth()
            }
        }
        .background(Color.screenBackground)
        .toolbar(.hidden, for: .navigationBar)
        .videoLauncher(selection: $selectedVideo)
    }
}

#Preview {
    NavigationStack { HomeView() }
        .modelContainer(for: [BookmarkedWords.self, StudyRecord.self,
                              VideoSession.self, VideoProgress.self],
                        inMemory: true)
}
