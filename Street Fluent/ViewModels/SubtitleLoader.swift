import Foundation
import NaturalLanguage

// JSON loader
enum SubtitleLoader {

    // one dictionary per language, loaded the first time it's needed
    private static var dictionaries: [TargetLanguage: [String: Vocabulary]] = [:]

    /// Looks for "<code>-dictionary.json" (e.g. zh-dictionary.json). Keyed by word id.
    private static func dictionary(for language: TargetLanguage) -> [String: Vocabulary] {
        if let loaded = dictionaries[language] { return loaded }

        var result: [String: Vocabulary] = [:]
        if let url = Bundle.main.url(forResource: "\(language.rawValue)-dictionary", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let entries = try? JSONDecoder().decode([DictionaryEntry].self, from: data) {
            for entry in entries {
                result[entry.id] = Vocabulary(
                    id: entry.id,
                    word: entry.word,
                    pinyin: entry.pinyin,
                    definitions: entry.definitions,
                    level: ProficiencyLevel(rawValue: entry.level ?? "")
                )
            }
        }
        dictionaries[language] = result
        return result
    }

    /// Load the dialogues for a video, with the words in each line
    static func loadDialogues(for videoID: String, language: TargetLanguage) -> [Dialogue] {
        guard let url = Bundle.main.url(forResource: videoID, withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let subtitleData = try? JSONDecoder().decode(SubtitleData.self, from: data)
        else {
            return []
        }

        let entries = dictionary(for: language)
        let byText = Dictionary(entries.values.map { ($0.word, $0) },
                                uniquingKeysWith: { first, _ in first })

        return subtitleData.dialogues.map { d in
            let ids = d.wordIds ?? []
            var words = ids.compactMap { entries[$0] }

            // A missing or unknown id: split the sentence ourselves so no word is lost
            if ids.isEmpty || words.count < ids.count {
                words = split(d.originalText, language: language, known: byText)
            }

            return Dialogue(
                id: UUID(),
                index: d.index,
                startTime: d.startTime,
                endTime: d.endTime,
                originalText: d.originalText,
                translatedText: d.translatedText,
                words: words
            )
        }
    }

    /// Apple's tokenizer finds word boundaries, even in Chinese (no spaces).
    /// Words we have no entry for get an empty definition, looked up when tapped.
    private static func split(_ text: String, language: TargetLanguage,
                              known: [String: Vocabulary]) -> [Vocabulary] {
        let tokenizer = NLTokenizer(unit: .word)
        tokenizer.string = text

        return tokenizer.tokens(for: text.startIndex..<text.endIndex).map { range in
            let word = String(text[range])
            return known[word] ?? Vocabulary(
                id: "\(language.rawValue)_\(word.lowercased())",
                word: word,
                pinyin: language.romanized(word),
                definitions: []
            )
        }
    }
}
