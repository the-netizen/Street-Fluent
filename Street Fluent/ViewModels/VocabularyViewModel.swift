import Foundation
import SwiftData

/// Shared state for the Vocabulary tab's three modes (Review / Writing / All Words).
@Observable
final class VocabularyViewModel {

    enum Mode: String, CaseIterable {
        case review = "Review"
        case writing = "Writing"
        case allWords = "All words"
    }

    var selectedMode: Mode = .review
    var searchText: String = ""

    // Word selected from All Words list → shows detail popup
    var selectedWord: BookmarkedWords?

    /// Card queue shared by Review and Writing.
    let deck = FlashcardViewModel()

    // MARK: - All Words helpers

    /// Closes the word popup and opens Review with that word on top.
    func practice(_ word: BookmarkedWords) {
        deck.bringToFront(word.wordId)
        selectedWord = nil
        selectedMode = .review
    }

    func filteredWords(from words: [BookmarkedWords]) -> [BookmarkedWords] {
        guard !searchText.isEmpty else { return words }
        let query = searchText.lowercased()
        return words.filter {
            $0.word.lowercased().contains(query) ||
            $0.pronunciation.lowercased().contains(query) ||
            $0.definitions.joined(separator: " ").lowercased().contains(query)
        }
    }

    func masteryCount(_ level: BookmarkedWords.MasteryLevel,
                      in words: [BookmarkedWords]) -> Int {
        words.filter { $0.masteryLevel == level }.count
    }
}
