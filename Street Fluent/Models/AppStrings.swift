import Foundation

/// Thin facade over `LocalizationManager`.
///
/// Every user-facing string goes through here so that the whole app
/// responds to the in-app language picker.  Simple strings are a
/// straight key lookup; strings that need formatting or branching
/// logic stay as computed properties.
///
/// The JSON files live in `Data/Localization/<languageCode>.json`.
/// To add a string: add the key to every JSON file, then expose it
/// here as a static property or function.
enum AppStrings {

    private static var L: LocalizationManager { .shared }

    // MARK: - Dictionary

    static var noDefinition: String { L.string(for: "dictionary.noDefinition") }

    // MARK: - Profile, accessibility, language names

    static var profileTitle: String       { L.string(for: "profile.title") }
    static var profileComingSoon: String  { L.string(for: "profile.comingSoon") }
    static var profilePlaceholder: String { L.string(for: "profile.placeholder") }
    static var speakWord: String          { L.string(for: "a11y.speakWord") }
    static var bookmark: String           { L.string(for: "a11y.bookmark") }
    static var language: String           { L.string(for: "a11y.language") }
    static func languageName(_ language: TargetLanguage) -> String {
        L.string(for: "language.\(language.rawValue)")
    }

    // MARK: - Writing tools

    static var pen: String    { L.string(for: "a11y.pen") }
    static var eraser: String { L.string(for: "a11y.eraser") }

    // MARK: - Videos

    static var searchVideos: String { L.string(for: "videos.searchPlaceholder") }

    // MARK: - Tabs

    static var tabHome: String       { L.string(for: "tabs.home") }
    static var tabVideos: String     { L.string(for: "tabs.videos") }
    static var tabVocabulary: String { L.string(for: "tabs.vocabulary") }

    // MARK: - Home sections

    static var suggestedVideos: String  { L.string(for: "home.suggestedVideos") }
    static var continueWatching: String { L.string(for: "home.continueWatching") }
    static var today: String            { L.string(for: "home.today") }
    static var yesterday: String        { L.string(for: "home.yesterday") }

    static func videoCount(_ count: Int) -> String {
        count == 1
            ? L.string(for: "home.videoCount.one")
            : L.string(for: "home.videoCount.other", count)
    }

    static func sentencesAndWords(sentences: Int, words: Int) -> String {
        L.string(for: "home.sentencesAndWords", sentences, words)
    }

    static var noVideosYet: String   { L.string(for: "home.noVideosYet") }
    static var noVideosOnDay: String { L.string(for: "home.noVideosOnDay") }

    // MARK: - Video actions

    static var watch: String      { L.string(for: "video.watch") }
    static var resume: String     { L.string(for: "video.resume") }
    static var watchAgain: String { L.string(for: "video.watchAgain") }
    static var start: String      { L.string(for: "video.start") }
    static var retry: String      { L.string(for: "video.retry") }
    static var transcript: String { L.string(for: "video.transcript") }

    // MARK: - Filters

    static var all: String { L.string(for: "filter.all") }

    // MARK: - Proficiency levels

    static func levelName(_ level: ProficiencyLevel) -> String {
        switch level {
        case .beginner:     return L.string(for: "levels.beginner")
        case .elementary:   return L.string(for: "levels.elementary")
        case .intermediate: return L.string(for: "levels.intermediate")
        case .advanced:     return L.string(for: "levels.advanced")
        }
    }

    // MARK: - Score card

    static var dialoguesSpoken: String { L.string(for: "score.dialoguesSpoken") }
    static var accuracy: String        { L.string(for: "score.accuracy") }
    static var tryAgain: String        { L.string(for: "score.tryAgain") }
    static var done: String            { L.string(for: "score.done") }

    // MARK: - Speaking feedback

    static func pronunciationFeedback(score: Int) -> String {
        switch score {
        case 80...100: return L.string(for: "speaking.feedback.excellent")
        case 60...79:  return L.string(for: "speaking.feedback.good")
        case 40...59:  return L.string(for: "speaking.feedback.fair")
        default:       return L.string(for: "speaking.feedback.needsWork")
        }
    }

    // MARK: - Flashcards / Vocabulary

    static var dailyReview: String   { L.string(for: "flashcard.dailyReview") }
    static var noWordsSaved: String  { L.string(for: "flashcard.noWordsSaved") }
    static var bookmarkHint: String  { L.string(for: "flashcard.bookmarkHint") }
    static var tapToReveal: String   { L.string(for: "flashcard.tapToReveal") }
    static var removeBookmarkTitle: String   { L.string(for: "flashcard.removeTitle") }
    static var removeBookmarkMessage: String { L.string(for: "flashcard.removeMessage") }
    static var removeBookmarkConfirm: String { L.string(for: "flashcard.removeConfirm") }
    static var removeBookmarkKeep: String    { L.string(for: "flashcard.removeKeep") }
    static var iKnowIt: String       { L.string(for: "flashcard.iKnowIt") }
    static var iForgotIt: String     { L.string(for: "flashcard.iForgotIt") }
    static var forgot: String        { L.string(for: "flashcard.forgot") }
    static var known: String         { L.string(for: "flashcard.known") }

    // MARK: - Vocabulary

    static var vocabTitle: String         { L.string(for: "vocab.title") }
    static var vocabReview: String        { L.string(for: "vocab.review") }
    static var vocabWriting: String       { L.string(for: "vocab.writing") }
    static var vocabAllWords: String      { L.string(for: "vocab.allWords") }
    static var vocabSearch: String        { L.string(for: "vocab.searchPlaceholder") }
    static var vocabLearning: String      { L.string(for: "vocab.learning") }
    static var vocabFamiliar: String      { L.string(for: "vocab.familiar") }
    static var vocabMastered: String      { L.string(for: "vocab.mastered") }
    static var vocabForgot: String        { L.string(for: "vocab.forgot") }
    static var vocabIKnowIt: String       { L.string(for: "vocab.iKnowIt") }
    static var vocabPractice: String      { L.string(for: "vocab.practice") }
    static var vocabAddNewWord: String    { L.string(for: "vocab.addNewWord") }
    static var vocabNoWordsYet: String    { L.string(for: "vocab.noWordsYet") }
    static var vocabNoWordsHint: String   { L.string(for: "vocab.noWordsHint") }
    static var vocabNoResults: String     { L.string(for: "vocab.noResults") }
    static var vocabDone: String          { L.string(for: "vocab.done") }
    static var vocabExample: String       { L.string(for: "vocab.example") }
    static var vocabDefinition: String    { L.string(for: "vocab.definition") }

    // New word flow
    static var newWordTitle: String              { L.string(for: "vocab.newWord.title") }
    static var newWordWordPlaceholder: String     { L.string(for: "vocab.newWord.wordPlaceholder") }
    static var newWordPronunciationPlaceholder: String { L.string(for: "vocab.newWord.pronunciationPlaceholder") }
    static var newWordDefinitionPlaceholder: String    { L.string(for: "vocab.newWord.definitionPlaceholder") }
    static var newWordPartOfSpeechPlaceholder: String  { L.string(for: "vocab.newWord.partOfSpeechPlaceholder") }
    static var newWordSave: String               { L.string(for: "vocab.newWord.save") }
    static var newWordCancel: String             { L.string(for: "vocab.newWord.cancel") }

    // MARK: - Accessibility

    static func streakLabel(_ count: Int) -> String {
        L.string(for: "a11y.streak", count)
    }

    static var previousWeek: String { L.string(for: "a11y.previousWeek") }
    static var nextWeek: String     { L.string(for: "a11y.nextWeek") }
    static var studied: String      { L.string(for: "a11y.studied") }
}
