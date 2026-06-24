import SwiftUI
import AVFoundation

enum VideoCardStyle {
    case horizontal
    case grid
}

struct VideoCard: View {
    let video: Video
    let style: VideoCardStyle
    let showLevelBadge: Bool

    // Duration read from the video file itself,
    @State private var duration: TimeInterval?
    
    init(video: Video, style: VideoCardStyle = .horizontal) {
        self.video = video
        self.style = style
        self.showLevelBadge = true
    }
    
    //initializer for grid style
    init(video: Video, style: VideoCardStyle, showLevelBadge: Bool) {
        self.video = video
        self.style = style
        self.showLevelBadge = showLevelBadge
    }

    private var formattedDuration: String {
        guard let duration else { return "" }
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Thumbnail
            thumbnailView

            // Title
            Text(video.title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.black)
                .lineLimit(2)
                .frame(
                    width: style == .horizontal ? 120 : nil,
                    alignment: .leading
                )
        }
        .padding(6)
        .background(Color(.white).opacity(0.8))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(.primary, lineWidth: 1)
        )
        .task { await loadDurationIfNeeded() }
    }

    // Checks the shared cache first; only hits the network if this
    // video's duration hasn't been read before in this app session.
    private func loadDurationIfNeeded() async {
        if let cached = VideoDurationCache.shared.duration(for: video.id) {
            duration = cached
            return
        }
        guard let url = URL(string: video.videoURL) else { return }
        let asset = AVURLAsset(url: url)
        do {
            let cmDuration = try await asset.load(.duration)
            let seconds = CMTimeGetSeconds(cmDuration)
            guard seconds.isFinite else { return }
            VideoDurationCache.shared.store(seconds, for: video.id)
            duration = seconds
        } catch {
            // Silently skip — a missing duration badge isn't worth
            // surfacing an error for; the card still works without it.
        }
    }
    
    // Thumnail only
    var thumbnailView: some View {
        ZStack(alignment: .bottomTrailing) {
            ZStack(alignment: .topTrailing) {
                Group {
                    if let cached = ImageCache.shared.image(for: video.thumbnailURL) {
                        // Already downloaded by another VideoCard for this
                        // same video — reuse instantly, no network call.
                        cached
                            .resizable()
                            .aspectRatio(16/9, contentMode: .fill)
                    } else if let url = URL(string: video.thumbnailURL) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(16/9, contentMode: .fill)
                                    .onAppear {
                                        ImageCache.shared.store(image, for: video.thumbnailURL)
                                    }
                            case .failure:
                                placeholderThumbnail
                            case .empty:
                                // placeholder
                                Rectangle()
                                    .fill(Color.gray.opacity(0.1))
                                    .overlay { ProgressView() }
                            @unknown default:
                                placeholderThumbnail
                            }
                        }
                    } else {
                        placeholderThumbnail
                    }
                }
                .aspectRatio(16/9, contentMode: .fit)
                .frame(width: style == .horizontal ? 130 : nil,
                       height: style == .horizontal ? 80 : nil)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                
//                if showLevelBadge {
//                    Text(video.level.chineseDisplayName)
//                        .font(.caption2)
//                        .fontWeight(.heavy)
//                        .foregroundColor(.tangerine)
//                        .padding(.horizontal, 6)
//                        .padding(.vertical, 4)
//
//
//                }
            }
            
            if duration != nil {
                Text(formattedDuration)
                    .font(.caption2)
                    .fontWeight(.bold)
                    .padding(.vertical, 3)
                    .foregroundColor(.white)
                    .padding(.horizontal, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 5)
                            .fill(.black.opacity(0.5))
                    )
                    .padding(.bottom, 6)
            }
        }//z
    }//thumbnailView

    // Shown when there's no valid URL, or the image fails to load
    private var placeholderThumbnail: some View {
        Rectangle()
            .fill(Color.gray.opacity(0.2))
            .overlay {
                Image(systemName: "play.fill")
                    .font(style == .grid ? .title : .title3)
                    .foregroundColor(.gray.opacity(0.5))
            }
    }
    
}

#Preview("Horizontal Style") {
    VideoCard(video: VideoRepository.shared.videos.first ?? PreviewData.sampleVideo, style: .horizontal)
}

#Preview("Grid Style - With Badge") {
    VideoCard(video: VideoRepository.shared.videos.first ?? PreviewData.sampleVideo, style: .grid, showLevelBadge: true)
}

#Preview("Grid Style - No Badge") {
    VideoCard(video: VideoRepository.shared.videos.first ?? PreviewData.sampleVideo, style: .grid, showLevelBadge: false)
}
