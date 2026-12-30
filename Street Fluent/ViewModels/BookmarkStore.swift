import SwiftUI
import SwiftData

/// Saving and removing words, so views only need one line.
/// (Same idea as WritingStore for handwriting.)
enum BookmarkStore {

    /// Bookmarked words are the ones shown in review. Un-bookmarking never
    /// deletes: the word stays in All words.
    static func toggle(_ word: BookmarkedWords) {
        word.isBookmarked.toggle()
    }

    /// Deleting is only offered for words you typed yourself. Asks first.
    static func confirmDelete(_ word: BookmarkedWords, in context: ModelContext,
                              beforeDelete: @escaping () -> Void = {}) {
        PopupCenter.shared.confirm(ConfirmationRequest(
            title: AppStrings.deleteWordTitle,
            message: AppStrings.deleteWordMessage,
            confirmTitle: AppStrings.deleteWordConfirm,
            cancelTitle: AppStrings.deleteWordCancel,
            onConfirm: {
                beforeDelete()   // lets the screen stop showing the word first
                withAnimation { context.delete(word) }
            }
        ))
    }

    /// The bookmark button in the video's dictionary popup.
    /// `saved` is the word if it's already stored, otherwise nil.
    static func toggle(_ vocabulary: Vocabulary, saved: BookmarkedWords?,
                       details: WordDetails?, in context: ModelContext) {
        if let saved {
            toggle(saved)
        } else {
            let bookmark = BookmarkedWords(from: vocabulary)
            if let details { WordEnricher.fill(bookmark, from: details) }
            context.insert(bookmark)
        }
    }

    /// A word typed in by hand (slang, dialect...).
    static func addCustomWord(_ word: String, pronunciation: String, definition: String,
                              partOfSpeech: String, language: TargetLanguage,
                              in context: ModelContext) {
        // ids start with the language code; the time keeps them unique
        let name = word.lowercased().replacingOccurrences(of: " ", with: "_")
        let id = "\(language.rawValue)_custom_\(name)_\(Int(Date().timeIntervalSince1970))"

        context.insert(BookmarkedWords(wordId: id, word: word, pronunciation: pronunciation,
                                       definitions: [definition], partOfSpeech: partOfSpeech,
                                       isCustom: true))
    }
}
