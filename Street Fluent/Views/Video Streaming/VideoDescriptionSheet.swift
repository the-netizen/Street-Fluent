import SwiftUI
import SwiftData

struct VideoDescriptionSheet: View {
    let video: Video
    @Binding var startStreaming: Bool  // tells parent to open VideoStreaming
    @Binding var videoToStream: Video?  // directly set the video to stream
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            header

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    infoCard
                    if !video.dialogues.isEmpty {
                        transcript
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
        }
        .readableWidth()
        // the button stays at the bottom while the transcript scrolls
        .safeAreaInset(edge: .bottom) { startButton }
        .presentationBackground(Color.screenBackground)  // white / dark grey
        .presentationDragIndicator(.visible)
        .task { await VideoDurationCache.shared.load(for: video) }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Text(video.title)
                .font(.largeTitle)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
            Spacer()
            DifficultyTag(level: video.level, isLarge: true)
        }
        .padding(.horizontal, 19)
        .padding(.top, 30)
        .padding(.bottom, 14)
    }

    /// Dark card: thumbnail on the left, description and counts on the right.
    /// Slate is the same in light and dark mode, so its text is always white.
    private var infoCard: some View {
        HStack(alignment: .top, spacing: 14) {
            thumbnail

            VStack(alignment: .leading, spacing: 14) {
                Text(video.description)
                    .font(.subheadline.weight(.light))
                Text(video.detailText)
                    .font(.footnote.weight(.light))
                    .opacity(0.9)
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 17)
        .background(Color.slate, in: .rect(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.black, lineWidth: 1))
    }

    private var thumbnail: some View {
        VideoThumbnail(video: video)
            .frame(width: 145, height: 84)
            .clipShape(.rect(cornerRadius: 10))
            // same soft edge as the thumbnail on the Home card
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(.white.opacity(0.3), lineWidth: 2))
            .overlay(alignment: .bottomTrailing) {
                DurationBadge(video: video)
                    .padding(4)
            }
    }

    private var transcript: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(AppStrings.transcript)
                .font(.title3.weight(.semibold))
                .padding(.bottom, 14)

            ForEach(video.dialogues) { dialogue in
                VStack(alignment: .leading) {
                    Text(dialogue.originalText)
                    Text(dialogue.translatedText)
                }
                .font(.subheadline.weight(.light))
            }
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var startButton: some View {
        Button {
            videoToStream = video  // Set immediately
            startStreaming = true
            dismiss()
        } label: {
            HStack(spacing: 20) {
                Text(AppStrings.start)
                Image(systemName: "arrow.forward")  // flips for Arabic
            }
            .font(.title3.weight(.semibold))
            .foregroundStyle(.black)  // readable on yellow in both modes
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(Color.appAccent, in: .rect(cornerRadius: 20))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 35)
        .padding(.vertical, 12)
        .readableWidth(500)
        .background(Color.screenBackground)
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
