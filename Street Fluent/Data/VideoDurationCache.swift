import Foundation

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
}
