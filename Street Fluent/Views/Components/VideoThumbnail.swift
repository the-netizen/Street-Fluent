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

/// Bottom strip of a thumbnail: progress on the left, duration on the right.
struct ThumbnailFooter: View {
    let video: Video
    let fraction: Double?        // nil = no bar

    var body: some View {
        HStack(spacing: 6) {
            if let fraction {
                ProgressBar(fraction: fraction)
            } else {
                Spacer()         // keeps the duration on the right
            }
            DurationBadge(video: video)
        }
    }
}

/// Thin rounded bar that fills from the leading edge. `fraction` is 0...1.
private struct ProgressBar: View {
    let fraction: Double

    var body: some View {
        GeometryReader { geo in
            Capsule()
                .fill(.white)
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(Color.tangerine)
                        .frame(width: geo.size.width * min(max(fraction, 0), 1))
                }
        }
        .frame(height: 4)
        .accessibilityHidden(true) // the text next to it already says the progress
    }
}

/// The length of a video, as a small dark capsule.
struct DurationBadge: View {
    let video: Video

    var body: some View {
        if let duration = VideoDurationCache.shared.duration(for: video) {
            Text(duration.minutesAndSeconds)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(.black.opacity(0.5), in: .rect(cornerRadius: 5))
        }
    }
}
