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

    /// A word being practised once. It joins the deck even if it isn't bookmarked.
    private(set) var practiceWordId: String?

    /// What Review and Writing show: bookmarked words, plus the one-time word.
    func reviewWords(from words: [BookmarkedWords]) -> [BookmarkedWords] {
        words.filter { $0.isBookmarked || $0.wordId == practiceWordId }
    }

    /// Answers the top card. A one-time word leaves once it's answered.
    func review(_ card: FlashcardViewModel.Card, known: Bool, words: [BookmarkedWords]) {
        deck.review(card, known: known, words: words)
        if card.wordId == practiceWordId { practiceWordId = nil }
    }

    // MARK: - All Words helpers

    /// Closes the word popup and opens Review with that word on top.
    func practice(_ word: BookmarkedWords) {
        practiceWordId = word.wordId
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
