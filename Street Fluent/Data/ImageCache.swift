import UIKit
import CryptoKit

/// Keeps thumbnails in memory and on disk, so each one is downloaded only once.
/// Files go in the Caches folder, which iOS may empty if the phone runs out of space.
final class ImageCache {
    static let shared = ImageCache()
    private init() {}

    // NSCache drops old images by itself when the phone needs memory
    private let memory = NSCache<NSString, UIImage>()
    private let folder = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]

    /// Returns a saved thumbnail straight away, or nil if we never downloaded it.
    func savedImage(for url: String) -> UIImage? {
        if let image = memory.object(forKey: url as NSString) { return image }
        guard let image = UIImage(contentsOfFile: file(for: url).path) else { return nil }
        memory.setObject(image, forKey: url as NSString)
        return image
    }

    /// Downloads the thumbnail and saves it for next time.
    func download(_ url: String) async -> UIImage? {
        guard let remote = URL(string: url),
              let (data, response) = try? await URLSession.shared.data(from: remote),
              (response as? HTTPURLResponse)?.statusCode == 200,
              let image = UIImage(data: data) else { return nil }

        try? data.write(to: file(for: url), options: .atomic)
        memory.setObject(image, forKey: url as NSString)
        return image
    }

    /// A short, safe file name made from the URL.
    private func file(for url: String) -> URL {
        let name = SHA256.hash(data: Data(url.utf8)).map { String(format: "%02x", $0) }.joined()
        return folder.appendingPathComponent("thumbnail-\(name)")
    }
}
