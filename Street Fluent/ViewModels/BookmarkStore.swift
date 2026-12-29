import SwiftUI
import SwiftData

/// Saving and removing words, so views only need one line.
/// (Same idea as WritingStore for handwriting.)
enum BookmarkStore {

    /// The bookmark button on a saved word. Words you typed yourself stay saved;
    /// dictionary words are removed, after asking.
    static func toggle(_ word: BookmarkedWords, in context: ModelContext) {
        if !word.isBookmarked {
            word.isBookmarked = true
        } else if word.isCustom {
            word.isBookmarked = false
        } else {
            confirmRemoval(of: word, in: context)
        }
    }

    /// Asks first; the word is only deleted if the user confirms.
    static func confirmRemoval(of word: BookmarkedWords, in context: ModelContext) {
        PopupCenter.shared.confirm(ConfirmationRequest(
            title: AppStrings.removeBookmarkTitle,
            message: AppStrings.removeBookmarkMessage,
            confirmTitle: AppStrings.removeBookmarkConfirm,
            cancelTitle: AppStrings.removeBookmarkKeep,
            onConfirm: { withAnimation { context.delete(word) } }
        ))
    }

    /// The bookmark button in the video's dictionary popup.
    /// `saved` is the existing bookmark, or nil if the word isn't saved yet.
    static func toggle(_ vocabulary: Vocabulary, saved: BookmarkedWords?,
                       details: WordDetails?, in context: ModelContext) {
        if let saved {
            context.delete(saved)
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
