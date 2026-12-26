import Foundation

/// One card in Home's video row: a video plus how far the user got in it.
struct HomeVideoItem: Identifiable {
    enum Status {
        case new
        case inProgress(done: Int, total: Int)
        case finished
    }

    let video: Video
    let status: Status

    var id: String { video.id }

    /// Dialogue to start playing from.
    var startIndex: Int {
        if case .inProgress(let done, _) = status { return done }
        return 0
    }

    /// 0...1 for the progress bar overlay. nil = don't show a bar.
    var progressFraction: Double? {
        switch status {
        case .new: return nil
        case .inProgress(let done, let total): return total > 0 ? Double(done) / Double(total) : 0
        case .finished: return 1
        }
    }

    /// Always shows sentence and word counts, matching the Figma design.
    var detailText: String {
        AppStrings.sentencesAndWords(sentences: video.dialogues.count, words: video.wordCount)
    }

    var buttonTitle: String {
        switch status {
        case .new: return AppStrings.watch
        case .inProgress: return AppStrings.resume
        case .finished: return AppStrings.watchAgain
        }
    }
}

/// Everything the video row needs to draw itself.
struct HomeVideoSectionData {
    let title: String
    let items: [HomeVideoItem]
    let emptyMessage: String
}

/// What to open in VideoStreaming. Hashable so `navigationDestination(item:)` can use it.
struct StreamRequest: Hashable {
    let videoID: String
    let startIndex: Int
}
