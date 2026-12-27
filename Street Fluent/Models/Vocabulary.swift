import Foundation

struct Vocabulary: Identifiable, Codable {
    let id: String
    let word: String
    let pinyin: String?
    let definitions: [String]
    let level: ProficiencyLevel?
    let partOfSpeech: String?
    let exampleSentence: String?
    let examplePronunciation: String?
    let exampleTranslation: String?

    enum CodingKeys: String, CodingKey {
        case id, word, pinyin, definitions, level
        case partOfSpeech, exampleSentence, examplePronunciation, exampleTranslation
    }

    init(
        id: String,
        word: String,
        pinyin: String? = nil,
        definitions: [String],
        level: ProficiencyLevel? = nil,
        partOfSpeech: String? = nil,
        exampleSentence: String? = nil,
        examplePronunciation: String? = nil,
        exampleTranslation: String? = nil
    ) {
        self.id = id
        self.word = word
        self.pinyin = pinyin
        self.definitions = definitions
        self.level = level
        self.partOfSpeech = partOfSpeech
        self.exampleSentence = exampleSentence
        self.examplePronunciation = examplePronunciation
        self.exampleTranslation = exampleTranslation
    }
}
