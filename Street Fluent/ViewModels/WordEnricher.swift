import Foundation
import SwiftData

/// One place that completes a word: saved copy first, then Wiktionary
/// (definition) and Gemini (example + level) only for what is still missing.
enum WordEnricher {

    static func details(wordId: String, word: String, knownDefinitions: [String],
                        in context: ModelContext) async -> WordDetails? {
        // ids start with the language code: "zh_..."
        guard let language = TargetLanguage(rawValue: String(wordId.prefix(2))) else { return nil }

        let query = FetchDescriptor<WordDetails>(predicate: #Predicate { $0.wordId == wordId })
        let details = (try? context.fetch(query))?.first ?? WordDetails(wordId: wordId)
        context.insert(details)   // does nothing if it's already saved

        if details.definitions.isEmpty { details.definitions = knownDefinitions }
        if details.definitions.isEmpty || details.partOfSpeech.isEmpty,
           let entry = await DictionaryService.shared.lookup(word, language: language) {
            if details.definitions.isEmpty { details.definitions = entry.definitions }
            details.partOfSpeech = entry.partOfSpeech
        }

        if details.exampleSentence.isEmpty,
           let result = await GeminiService.describe(word, language: language) {
            details.level = result.level
            details.exampleSentence = result.example
            details.examplePronunciation = result.pronunciation
            details.exampleTranslation = result.translation
        }
        return details
    }

    /// Fetches whatever a saved word is still missing (used when its card is flipped).
    static func complete(_ word: BookmarkedWords, in context: ModelContext) async {
        guard word.exampleSentence.isEmpty || word.definitions.isEmpty,
              let details = await details(wordId: word.wordId, word: word.word,
                                          knownDefinitions: word.definitions, in: context)
        else { return }
        fill(word, from: details)
    }

    /// Copies the details onto a saved word without replacing what it already has.
    static func fill(_ bookmark: BookmarkedWords, from details: WordDetails) {
        if bookmark.definitions.isEmpty { bookmark.definitions = details.definitions }
        if bookmark.partOfSpeech.isEmpty { bookmark.partOfSpeech = details.partOfSpeech }
        if bookmark.exampleSentence.isEmpty, !details.exampleSentence.isEmpty {
            bookmark.difficultyLevel = details.level
            bookmark.exampleSentence = details.exampleSentence
            bookmark.examplePronunciation = details.examplePronunciation
            bookmark.exampleTranslation = details.exampleTranslation
        }
    }
}
