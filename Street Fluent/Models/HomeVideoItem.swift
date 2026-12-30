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

    /// 0...1 for the progress bar overlay. nil = don't show a bar.
    var progressFraction: Double? {
        switch status {
        case .new: return nil
        case .inProgress(let done, let total): return total > 0 ? Double(done) / Double(total) : 0
        case .finished: return 1
        }
    }
}

extension HomeVideoItem {
    /// Reads the status from saved progress. `fallback` is used when there is none.
    init(video: Video, record: VideoProgress?, fallback: Status) {
        guard let record else {
            self.init(video: video, status: fallback)
            return
        }
        self.init(video: video, status: record.isFinished
            ? .finished
            : .inProgress(done: record.dialogueIndex, total: record.dialogueCount))
    }
}

extension Video {
    /// "19 Sentences · 45 words", shown on the video cards and the description sheet.
    var detailText: String {
        AppStrings.sentencesAndWords(sentences: dialogues.count, words: wordCount)
    }
}

/// Everything the video row needs to draw itself.
struct HomeVideoSectionData {
    let title: String
    let items: [HomeVideoItem]
    let emptyMessage: String
}
