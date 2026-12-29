import Foundation
import SwiftData

/// Remembers how far the user got in ONE video, so Home can offer "Resume".
/// Different from VideoSession, which is only saved when a video is finished.
@Model
class VideoProgress {
    @Attribute(.unique) var videoID: String  // one record per video
    var dialogueIndex: Int                   // where to resume from (0-based)
    var dialogueCount: Int
    var isFinished: Bool
    var lastWatched: Date
    var watchedDays: [Date]                  // midnight of each day it was watched

    init(videoID: String) {
        self.videoID = videoID
        self.dialogueIndex = 0
        self.dialogueCount = 0
        self.isFinished = false
        self.lastWatched = Date()
        self.watchedDays = []
    }

    /// Dialogue to start playing from. A finished video starts over.
    var resumeIndex: Int { isFinished ? 0 : dialogueIndex }

    func update(dialogueIndex: Int, dialogueCount: Int, isFinished: Bool) {
        self.dialogueIndex = dialogueIndex
        self.dialogueCount = dialogueCount
        self.isFinished = isFinished
        lastWatched = Date()

        let today = Calendar.current.startOfDay(for: lastWatched)
        if !watchedDays.contains(today) { watchedDays.append(today) }
    }
}
