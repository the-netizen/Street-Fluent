import SwiftUI
import SwiftData

/// Home tab. Tapping a video card shows VideoDescriptionSheet first,
/// then "Start Session" pushes the streaming view — same flow as the Videos tab.
struct HomeView: View {
    @State private var viewModel = HomeViewModel()
    @State private var selectedVideo: Video?        // triggers description sheet
    @State private var videoToStream: Video?         // set by sheet's "Start Session"
    @State private var showStreaming = false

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
        .sheet(item: $selectedVideo) { video in
            VideoDescriptionSheet(
                video: video,
                startStreaming: $showStreaming,
                videoToStream: $videoToStream
            )
            .presentationDetents([.medium, .large])
        }
        .navigationDestination(isPresented: $showStreaming) {
            if let video = videoToStream {
                VideoStreaming(video: video, startIndex: startIndex(for: video.id))
                    .id(video.id)
            }
        }
    }

    /// Looks up saved progress so returning users auto-resume.
    private func startIndex(for videoID: String) -> Int {
        guard let saved = progress.first(where: { $0.videoID == videoID }),
              !saved.isFinished else { return 0 }
        return saved.dialogueIndex
    }
}

#Preview {
    NavigationStack { HomeView() }
        .modelContainer(for: [BookmarkedWords.self, StudyRecord.self,
                              VideoSession.self, VideoProgress.self],
                        inMemory: true)
}
