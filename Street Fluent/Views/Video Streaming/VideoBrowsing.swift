import SwiftUI

struct VideoBrowsing: View {
    @State private var selectedLevel: ProficiencyLevel? = nil
    @State private var selectedVideo: Video? = nil
    @State private var videoToStream: Video? = nil
    @State private var showStreaming = false
    private var settings = AppSettings.shared //to change videos based on language
    private var repository = VideoRepository.shared
    //    @Environment(\.dismiss) private var dismiss
    
    var filteredVideos: [Video] {
        repository.videos(for: selectedLevel)
            .filter { $0.language == settings.selectedLanguage }
    }
    
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16),
//        GridItem(.flexible(), spacing: 16)
    ]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                //filtering at top
                FilterView(selectedLevel: $selectedLevel, language: settings.selectedLanguage)
                    .padding(.horizontal)
                
                if repository.isLoading {
                    ProgressView()
                        .padding(.top, 60)
                } else if let errorMessage = repository.errorMessage {
                    VStack(spacing: 8) {
                        Text(errorMessage)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Button("Retry") {
                            Task { await repository.fetchVideos() }
                        }
                    }
                    .padding(.top, 60)
                } else {
                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(filteredVideos) { video in
                            VideoCard(video: video, style: .grid, showLevelBadge: selectedLevel == nil)
                                .onTapGesture {
                                    selectedVideo = video
                                }
                        }
                    }//vgrid
                    .padding(.horizontal, 16)
                }
            }//v
            .padding(.vertical, 20)
        }
//        .background(Color(.bg).opacity(0.5))
//        .background(Color(.systemBackground))
//        .navigationTitle("Video Browsing")
//        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedVideo) { video in
            VideoDescriptionSheet(video: video, startStreaming: $showStreaming, videoToStream: $videoToStream)
                .presentationDetents([.medium, .large])
        }
        .navigationDestination(isPresented: $showStreaming) {
            if let video = videoToStream {
                VideoStreaming(video: video)
                    .id(video.id) // create fresh view for each video id changed
            }
        }
    }
}

struct FilterView: View {
    @Binding var selectedLevel: ProficiencyLevel?
    var language: TargetLanguage
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                FilterOption(
                    title: "All",
//                    count: SampleData.videos.count,
                    isSelected: selectedLevel == nil
                ) {
                    selectedLevel = nil
                }

                // Level buttons
                ForEach(ProficiencyLevel.allCases) { level in
                    FilterOption(
                        title: language == .chinese ? level.chineseDisplayName : level.displayName,
//                        count: SampleData.videoCount(for: level),
                        isSelected: selectedLevel == level
                    ) {
                        selectedLevel = level
                    }
                }
            }//h
        }//scroll
    }
}

struct FilterOption: View {
    let title: String
//    let count: Int
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack{
                Text(title)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
                
//                Text("\(count)")
//                    .font(.caption)
//                    .foregroundColor(isSelected ? .white.opacity(0.8) : .secondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? Color.tangerine : Color.road.opacity(0.4))
            .foregroundColor(.primary)
            .cornerRadius(20)
        }
    }
}

#Preview {
    NavigationStack {
        VideoBrowsing()
    }
}
