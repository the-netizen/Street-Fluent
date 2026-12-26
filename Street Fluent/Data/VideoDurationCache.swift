import Foundation
import AVFoundation

// Holds video durations once they've been read from the video file,
// so scrolling a grid of VideoCards (or revisiting a screen) doesn't
// re-fetch the same duration over and over.
@Observable
class VideoDurationCache {
    static let shared = VideoDurationCache()
    private init() {}

    private var cache: [String: TimeInterval] = [:]

    func duration(for videoID: String) -> TimeInterval? {
        cache[videoID]
    }

    func store(_ duration: TimeInterval, for videoID: String) {
        cache[videoID] = duration
    }

    /// Reads the length from the video file, unless we already know it.
    func load(for video: Video) async {
        guard cache[video.id] == nil, let url = URL(string: video.videoURL) else { return }
        // A missing duration label isn't worth an error message, so failures are ignored
        guard let time = try? await AVURLAsset(url: url).load(.duration) else { return }
        if time.seconds.isFinite { store(time.seconds, for: video.id) }
    }
}
