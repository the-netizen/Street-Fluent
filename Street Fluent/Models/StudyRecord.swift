import Foundation
import SwiftData

@Model
class VideoSession {
    var id: UUID
    var videoID: String
    var videoTitle: String
    var date: Date
    var dialoguesAttempted: Int  //how many tries user did
    var dialoguesTotal: Int
    var avgScore: Int
    
    init(videoID: String, videoTitle: String, dialoguesAttempted: Int,
         dialoguesTotal: Int, avgScore: Int) {
        self.id = UUID()
        self.videoID = videoID
        self.videoTitle = videoTitle
        self.date = Date()
        self.dialoguesAttempted = dialoguesAttempted
        self.dialoguesTotal = dialoguesTotal
        self.avgScore = avgScore
    }
}

@Model
class StudyRecord {
    var id: UUID
    var date: Date
    var sessions: [VideoSession] = [] //save sessions in array

    init(date: Date) {
            self.id = UUID()
            self.date = date
            self.sessions = []
        }
}

