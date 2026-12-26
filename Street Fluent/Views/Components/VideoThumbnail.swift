import SwiftUI

/// Loads a video's thumbnail, using ImageCache so it only downloads once.
/// It fills whatever frame the parent gives it.
struct VideoThumbnail: View {
    let video: Video

    var body: some View {
        // Color.clear takes the parent's size; the image fills it and gets clipped.
        Color.clear
            .overlay { thumbnail }
            .clipped()
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let cached = ImageCache.shared.image(for: video.thumbnailURL) {
            cached.resizable().scaledToFill()
        } else if let url = URL(string: video.thumbnailURL) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .onAppear { ImageCache.shared.store(image, for: video.thumbnailURL) }
                case .empty:
                    Color.gray.opacity(0.1).overlay { ProgressView() }
                default:
                    placeholder
                }
            }
        } else {
            placeholder
        }
    }

    // Shown when there's no valid URL, or the image fails to load
    private var placeholder: some View {
        Color.gray.opacity(0.2)
            .overlay {
                Image(systemName: "play.fill")
                    .font(.title3)
                    .foregroundStyle(.gray.opacity(0.5))
            }
    }
}
