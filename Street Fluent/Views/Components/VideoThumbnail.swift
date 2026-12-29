import SwiftUI

/// Shows a video's thumbnail, using ImageCache so it only downloads once.
/// It fills whatever frame the parent gives it.
struct VideoThumbnail: View {
    let video: Video

    @State private var downloaded: UIImage?
    @State private var failed = false

    var body: some View {
        // Color.clear takes the parent's size; the image fills it and gets clipped.
        Color.clear
            .overlay { thumbnail }
            .clipped()
            .accessibilityHidden(true)
            .task(id: video.thumbnailURL) {
                guard ImageCache.shared.savedImage(for: video.thumbnailURL) == nil else { return }
                downloaded = await ImageCache.shared.download(video.thumbnailURL)
                failed = downloaded == nil
            }
    }

    @ViewBuilder
    private var thumbnail: some View {
        // a saved copy shows on the very first frame, with no spinner
        if let image = ImageCache.shared.savedImage(for: video.thumbnailURL) ?? downloaded {
            Image(uiImage: image).resizable().scaledToFill()
        } else if failed || URL(string: video.thumbnailURL) == nil {
            placeholder
        } else {
            Color.gray.opacity(0.1).overlay { ProgressView() }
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
