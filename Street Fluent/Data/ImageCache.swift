import SwiftUI

// for thumbnails
@Observable
class ImageCache {
    static let shared = ImageCache()
    private init() {}

    private var cache: [String: Image] = [:]

    func image(for url: String) -> Image? {
        cache[url]
    }

    func store(_ image: Image, for url: String) {
        cache[url] = image
    }
}
