import SwiftUI
import SwiftData

/// Videos tab: search, level chips and a grid of videos.
struct VideoBrowsing: View {
    @State private var viewModel = VideoBrowsingViewModel()
    @State private var selectedVideo: Video?
    @State private var videoToStream: Video?
    @State private var showStreaming = false
    @Query private var progress: [VideoProgress]
    private var repository = VideoRepository.shared

    // as many columns as fit: 2 on iPhone, more on iPad
    private let columns = [
        GridItem(.adaptive(minimum: 160, maximum: 320), spacing: 10)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                SearchField(prompt: AppStrings.searchVideos, text: $viewModel.searchText)
                    .padding(.horizontal, 16)

                FilterView(selectedLevel: $viewModel.selectedLevel)

                content
                    .padding(.top, 4)
            }
            .padding(.vertical, 8)
            .readableWidth(1000)
        }
        .scrollDismissesKeyboard(.immediately)
        .background(Color.screenBackground)
        .sheet(item: $selectedVideo) { video in
            VideoDescriptionSheet(video: video, startStreaming: $showStreaming, videoToStream: $videoToStream)
                .presentationDetents([.medium, .large])
        }
        .navigationDestination(isPresented: $showStreaming) {
            if let video = videoToStream {
                VideoStreaming(video: video, startIndex: viewModel.item(for: video, progress: progress).startIndex)
                    .id(video.id) // create fresh view for each video id changed
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        if repository.isLoading {
            ProgressView()
                .padding(.top, 60)
        } else if let errorMessage = repository.errorMessage {
            VStack(spacing: 8) {
                Text(errorMessage)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Button(AppStrings.retry) {
                    Task { await repository.fetchVideos() }
                }
            }
            .padding(.top, 60)
        } else {
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(viewModel.videos) { video in
                    Button { selectedVideo = video } label: {
                        VideoGridCard(item: viewModel.item(for: video, progress: progress))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
        }
    }
}

/// Row of level chips; "All" clears the filter.
struct FilterView: View {
    @Binding var selectedLevel: ProficiencyLevel?

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                FilterOption(title: AppStrings.all, isSelected: selectedLevel == nil) {
                    selectedLevel = nil
                }

                ForEach(ProficiencyLevel.allCases) { level in
                    FilterOption(title: AppStrings.levelName(level), isSelected: selectedLevel == level) {
                        selectedLevel = level
                    }
                }
            }
        }
        .contentMargins(.horizontal, 16, for: .scrollContent)
    }
}

struct FilterOption: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(isSelected ? .semibold : .regular))
                .padding(.horizontal, 16)
                .padding(.vertical, 9)
                .foregroundStyle(isSelected ? Color.black : Color.primary)
                .background(isSelected ? Color.appAccent : Color(.systemGray6), in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    NavigationStack {
        VideoBrowsing()
    }
    .modelContainer(for: VideoProgress.self, inMemory: true)
}
