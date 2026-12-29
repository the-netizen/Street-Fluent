import Foundation

/// Decides which videos the Videos tab shows.
@Observable
final class VideoBrowsingViewModel {
    var searchText = ""
    var selectedLevel: ProficiencyLevel?     // nil = all levels

    private let repository = VideoRepository.shared
    private let settings = AppSettings.shared

    /// Videos in the chosen language and level that match the search.
    var videos: [Video] {
        let inLevel = repository.videos(for: selectedLevel)
            .filter { $0.language == settings.selectedLanguage }
        guard !searchText.isEmpty else { return inLevel }

        return inLevel.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.description.localizedCaseInsensitiveContains(searchText)   // "topics"
        }
    }

    /// A video plus how far the user got, for the card's progress bar.
    func item(for video: Video, progress: [VideoProgress]) -> HomeVideoItem {
        guard let record = progress.first(where: { $0.videoID == video.id }) else {
            return HomeVideoItem(video: video, status: .new)
        }
        let status: HomeVideoItem.Status = record.isFinished
            ? .finished
            : .inProgress(done: record.dialogueIndex, total: record.dialogueCount)
        return HomeVideoItem(video: video, status: status)
    }
}
