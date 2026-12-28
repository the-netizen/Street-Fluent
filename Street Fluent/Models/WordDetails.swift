import Foundation
import SwiftData

/// Everything we looked up about one word. Saved for every opened word
/// (bookmarked or not), so nothing is ever generated twice.
@Model
class WordDetails {
    @Attribute(.unique) var wordId: String
    var definitions: [String] = []
    var partOfSpeech: String = ""
    var level: String = ""              // CEFR: A1 ... C2
    var exampleSentence: String = ""
    var examplePronunciation: String = ""
    var exampleTranslation: String = ""

    init(wordId: String) {
        self.wordId = wordId
    }
}
