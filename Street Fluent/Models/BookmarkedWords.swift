import Foundation
import SwiftData

@Model
class BookmarkedWords {
    var wordId: String
    var word: String
    @Attribute(originalName: "pinyin")
    var pronunciation: String
    var definitions: [String]
    var partOfSpeech: String = ""
    var difficultyLevel: String = "A1"
    var exampleSentence: String = ""
    var examplePronunciation: String = ""
    var exampleTranslation: String = ""
    var isCustom: Bool = false
    var isBookmarked: Bool = true
    var dateBookmarked: Date

    // SRS tracking
    var masteryLevel: MasteryLevel
    var lastReviewDate: Date?
    var nextReviewDate: Date

    // Full init for new code paths
    init(wordId: String, word: String, pronunciation: String = "",
         definitions: [String] = [], partOfSpeech: String = "",
         difficultyLevel: String = "A1",
         exampleSentence: String = "", examplePronunciation: String = "",
         exampleTranslation: String = "",
         isCustom: Bool = false, isBookmarked: Bool = true) {
        self.wordId = wordId
        self.word = word
        self.pronunciation = pronunciation
        self.definitions = definitions
        self.partOfSpeech = partOfSpeech
        self.difficultyLevel = difficultyLevel
        self.exampleSentence = exampleSentence
        self.examplePronunciation = examplePronunciation
        self.exampleTranslation = exampleTranslation
        self.isCustom = isCustom
        self.isBookmarked = isBookmarked
        self.dateBookmarked = Date()
        self.masteryLevel = .new
        self.lastReviewDate = nil
        self.nextReviewDate = Date()
    }

    // Legacy init — keeps existing code working (DictionaryPopup, SubtitleLoader)
    convenience init(from vocabulary: Vocabulary) {
        self.init(
            wordId: vocabulary.id,
            word: vocabulary.word,
            pronunciation: vocabulary.pinyin ?? "",
            definitions: vocabulary.definitions,
            partOfSpeech: vocabulary.partOfSpeech ?? "",
            difficultyLevel: vocabulary.level?.cefrLabel ?? "A1",
            exampleSentence: vocabulary.exampleSentence ?? "",
            examplePronunciation: vocabulary.examplePronunciation ?? "",
            exampleTranslation: vocabulary.exampleTranslation ?? ""
        )
    }

    func belongs(to language: TargetLanguage) -> Bool {
        wordId.hasPrefix(language.rawValue + "_")
    }

    enum MasteryLevel: Int, Codable {
        case new = 0
        case learning = 1
        case known = 2

        var label: String {
            switch self {
            case .new:      return "Learning"
            case .learning: return "Familiar"
            case .known:    return "Mastered"
            }
        }
    }

    func markKnown() {
        lastReviewDate = Date()
        switch masteryLevel {
        case .new:
            masteryLevel = .learning
            nextReviewDate = Calendar.current.date(byAdding: .day, value: 3, to: Date())!
        case .learning:
            masteryLevel = .known
            nextReviewDate = Calendar.current.date(byAdding: .day, value: 7, to: Date())!
        case .known:
            nextReviewDate = Calendar.current.date(byAdding: .day, value: 14, to: Date())!
        }
    }

    func markLearning() {
        lastReviewDate = Date()
        masteryLevel = .learning
        nextReviewDate = Calendar.current.date(byAdding: .day, value: 1, to: Date())!
    }
}


