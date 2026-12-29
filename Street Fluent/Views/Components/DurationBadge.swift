import SwiftUI

/// The length of a video, as a small dark capsule.
/// The one badge used on every thumbnail, so they always match.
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
