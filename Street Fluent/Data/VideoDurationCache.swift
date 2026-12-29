import Foundation
import AVFoundation

/// Remembers each video's length. It's read from the video file once,
/// then saved in UserDefaults (good for small values like this).
@Observable
class VideoDurationCache {
    static let shared = VideoDurationCache()

    private let storageKey = "videoDurations"
    private var cache: [String: TimeInterval]   // keyed by video URL

    private init() {
        cache = UserDefaults.standard.dictionary(forKey: storageKey) as? [String: TimeInterval] ?? [:]
    }

    func duration(for video: Video) -> TimeInterval? {
        cache[video.videoURL]
    }

    /// Reads the length from the video file, unless we already know it.
    func load(for video: Video) async {
        guard cache[video.videoURL] == nil, let url = URL(string: video.videoURL) else { return }
        // A missing duration label isn't worth an error message, so failures are ignored
        guard let time = try? await AVURLAsset(url: url).load(.duration),
              time.seconds.isFinite else { return }
        cache[video.videoURL] = time.seconds
        UserDefaults.standard.set(cache, forKey: storageKey)
    }
}
