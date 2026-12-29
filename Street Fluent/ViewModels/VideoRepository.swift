import Foundation
import FirebaseFirestore

// This replaces SampleData as the source of truth for the video list.
// One shared instance (.shared) so VideoBrowsing and HomeView both
// read the SAME fetched list, instead of each hitting Firestore separately.
@Observable
class VideoRepository {
    static let shared = VideoRepository()

    var videos: [Video] = []
    var isLoading = false
    var errorMessage: String? = nil

    private init() {} // force everyone to use .shared

    /// Shows the copy Firestore saved on the device first, then checks the server
    /// for changes. Call this once, e.g. from RootTabView's .task, on app launch.
    func fetchVideos() async {
        errorMessage = nil
        let collection = Firestore.firestore().collection("videos")

        // 1) instant: whatever was downloaded last time (empty on first launch)
        if videos.isEmpty, let saved = try? await collection.getDocuments(source: .cache) {
            videos = makeVideos(from: saved)
        }
        isLoading = videos.isEmpty   // spinner only when there's nothing to show

        // 2) fresh: replaces the list if videos were added or edited
        do {
            videos = makeVideos(from: try await collection.getDocuments())
        } catch {
            if videos.isEmpty { errorMessage = "Couldn't load videos. Check your connection." }
            print("🔥 Firestore fetch failed: \(error)")
        }
        isLoading = false
    }

    /// Turns Firestore documents into Videos, skipping incomplete ones.
    private func makeVideos(from snapshot: QuerySnapshot) -> [Video] {
        // We build Video by hand (not snapshot.data(as:)) because
        // dialogues/duration aren't stored in Firestore — they come
        // from the local subtitle JSON and the video file itself.
        var loadedVideos: [Video] = []

        for document in snapshot.documents {
            let data = document.data()
            let id = document.documentID // e.g. "zh_001"

            guard
                let title = data["title"] as? String,
                let description = data["description"] as? String,
                let thumbnailURL = data["thumbnailURL"] as? String,
                let videoURL = data["videoURL"] as? String,
                let languageRaw = data["language"] as? String,
                let levelRaw = data["level"] as? String
            else {
                print("⚠️ Skipped \(id): missing one of title/description/thumbnailURL/videoURL/language/level. Raw data: \(data)")
                continue
            }

            guard let language = TargetLanguage(rawValue: languageRaw) else {
                print("⚠️ Skipped \(id): \"\(languageRaw)\" isn't a valid TargetLanguage raw value (expected zh/en/ar)")
                continue
            }

            guard let level = ProficiencyLevel(rawValue: levelRaw) else {
                print("⚠️ Skipped \(id): \"\(levelRaw)\" isn't a valid ProficiencyLevel raw value")
                continue
            }

            // isFeatured defaults to false if the field isn't set at all —
            // so most videos never need this field typed in Firestore.
            let isFeatured = data["isFeatured"] as? Bool ?? false

            // dialogues load from the local subtitle JSON, matched by id
            // (e.g. "zh_001" looks for "zh_001.json" in the app bundle)
            let dialogues = SubtitleLoader.loadDialogues(for: id, language: language)

            let video = Video(
                id: id,
                title: title,
                description: description,
                thumbnailURL: thumbnailURL,
                videoURL: videoURL,
                language: language,
                level: level,
                dialogues: dialogues,
                isFeatured: isFeatured,
                dateAdded: (data["dateAdded"] as? Timestamp)?.dateValue() ?? Date()
            )
            loadedVideos.append(video)
        }

        return loadedVideos
    }

    // Same helper shapes SampleData used to have, now backed by the fetched list
    var featuredVideos: [Video] {
        videos.filter { $0.isFeatured }
    }

    func videos(for level: ProficiencyLevel?) -> [Video] {
        guard let level else { return videos }
        return videos.filter { $0.level == level }
    }

    func video(for id: String) -> Video? {
        videos.first { $0.id == id }
    }
}
