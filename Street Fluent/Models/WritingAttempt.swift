import Foundation
import SwiftData

/// Stores one PencilKit drawing for a word so the user's handwriting
/// persists between sessions. Keyed by wordId so both the Vocabulary
/// Writing mode and PracticeArea canvas share the same saved attempt.
@Model
class WritingAttempt {
    @Attribute(.unique) var wordId: String
    var drawingData: Data
    var lastModified: Date
    var isNormalized: Bool = false   // false = saved before WritingStore existed

    init(wordId: String, drawingData: Data) {
        self.wordId = wordId
        self.drawingData = drawingData
        self.lastModified = Date()
        self.isNormalized = true
    }
}
