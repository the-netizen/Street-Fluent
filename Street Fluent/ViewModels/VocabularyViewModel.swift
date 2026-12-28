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

    // MARK: - Card queue (shared by Review & Writing)

    struct Card: Identifiable {
        let id = UUID()
        let wordId: String
    }

    private(set) var queue: [Card] = []
    private(set) var reviewCount = 0
    private var roundSize = 0   // how many cards this round started with

    func sync(with words: [BookmarkedWords]) {
        let savedIds = Set(words.map(\.wordId))
        let before = queue.count
        queue.removeAll { !savedIds.contains($0.wordId) }
        reviewCount += before - queue.count
        roundSize -= before - queue.count
        refillIfEmpty(from: words)
    }

    func visibleCards(from words: [BookmarkedWords]) -> [(card: Card, word: BookmarkedWords)] {
        queue.prefix(4).compactMap { card in
            guard let word = words.first(where: { $0.wordId == card.wordId }) else { return nil }
            return (card, word)
        }
    }

    func review(_ card: Card, known: Bool, words: [BookmarkedWords]) {
        if let word = words.first(where: { $0.wordId == card.wordId }) {
            if known { word.markKnown() } else { word.markLearning() }
        }
        queue.removeAll { $0.id == card.id }
        reviewCount += 1
        refillIfEmpty(from: words)
    }

    private func refillIfEmpty(from words: [BookmarkedWords]) {
        guard queue.isEmpty else { return }
        let due = words.filter { $0.nextReviewDate <= Date() }
        let next = due.isEmpty ? words.shuffled() : due
        queue = next.map { Card(wordId: $0.wordId) }
        roundSize = queue.count
    }

    // MARK: - All Words helpers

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

    var currentIndex: Int {
        queue.isEmpty ? 0 : roundSize - queue.count + 1
    }

    var totalCount: Int {
        roundSize
    }
}
