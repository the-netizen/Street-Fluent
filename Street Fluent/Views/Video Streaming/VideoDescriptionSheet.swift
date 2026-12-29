import SwiftUI
import SwiftData

struct VideoDescriptionSheet: View {
    let video: Video
    @Binding var startStreaming: Bool  // tells parent to open VideoStreaming
    @Binding var videoToStream: Video?  // directly set the video to stream
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            
            HStack {
                Text(video.title)
                    .font(.title3)
                    .fontWeight(.bold)
                Spacer()
                // add number of new words later
                Text(AppStrings.levelName(video.level))
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 30)
            .padding(.top, 20)
            .padding(.bottom, 16)
            
            ScrollView {
                VStack(spacing: 16) {
                    ZStack {
                        //fixed thumbnail size
                        Rectangle()
                            .fill(Color.clear)
                            .frame(height: 80)
                        
                        HStack(alignment: .top) {
                            //video thumbnail
                            thumbnail
                            
                            Spacer().frame(width: 20)
                            
                            // Description text area
                            Text(video.description)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }// description area
                    .frame(maxWidth: .infinity)
                    .padding(12)
                    .background(Color(.systemBackground).opacity(0.2))
                    .cornerRadius(12)
                    .overlay{
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(.primary, lineWidth: 1)
                    }
                    
                    //transcript
                    if !video.dialogues.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(AppStrings.transcript)
                                .font(.headline)
                                .padding(.bottom, 20)
                            
                            ForEach(video.dialogues) { dialogue in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(dialogue.originalText)
                                        .font(.subheadline)
                                        .foregroundColor(.primary)
                                    Text(dialogue.translatedText)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.systemBackground).opacity(0.5))
                        .cornerRadius(12)
                        .overlay{
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(.primary, lineWidth: 1)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 80)
            }
            
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button {
                        videoToStream = video  // Set immediately
                        startStreaming = true
                        dismiss()
                    } label: {
                        HStack(spacing: 4) {
                            Text(AppStrings.start)
                                .fontWeight(.semibold)
                            Image(systemName: "chevron.right")
                        }
                        .foregroundColor(.tangerine)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 15)
            }
            .background(.ultraThinMaterial)
            .overlay(
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(.primary),
                alignment: .top
            ) //line border
        }
        .background(Color.sage.opacity(0.7))
        .task { await VideoDurationCache.shared.load(for: video) }
    }

    private var thumbnail: some View {
        VideoThumbnail(video: video)
            .frame(width: 130, height: 80)
            .clipShape(.rect(cornerRadius: 8))
            .overlay(alignment: .bottomTrailing) {
                DurationBadge(video: video)
                    .padding(.bottom, 6)
            }
    }
}

// MARK: - Opening a video (Home and Videos)

extension View {
    /// Selecting a video shows the description sheet; "Start" then opens the player
    /// where the user left off.
    func videoLauncher(selection: Binding<Video?>) -> some View {
        modifier(VideoLauncher(selectedVideo: selection))
    }
}

private struct VideoLauncher: ViewModifier {
    @Binding var selectedVideo: Video?
    @State private var videoToStream: Video?      // set by the sheet's "Start"
    @State private var showStreaming = false
    @Query private var progress: [VideoProgress]

    func body(content: Content) -> some View {
        content
            .sheet(item: $selectedVideo) { video in
                VideoDescriptionSheet(video: video, startStreaming: $showStreaming,
                                      videoToStream: $videoToStream)
                    .presentationDetents([.medium, .large])
            }
            .navigationDestination(isPresented: $showStreaming) {
                if let video = videoToStream {
                    let saved = progress.first { $0.videoID == video.id }
                    VideoStreaming(video: video, startIndex: saved?.resumeIndex ?? 0)
                        .id(video.id)             // a fresh screen for each video
                }
            }
    }
}

#Preview {
    VideoDescriptionSheet(video: PreviewData.sampleVideo, startStreaming: .constant(true), videoToStream: .constant(nil))
}
