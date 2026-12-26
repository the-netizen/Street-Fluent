import Foundation

/// Decides which flashcard comes next. The swipe animation stays in FlashcardView.
@Observable
class FlashcardViewModel {
    /// A place in the queue. It stores the word's id, not the word itself:
    /// if a bookmark gets deleted, we never touch a deleted database object.
    struct Card: Identifiable {
        let id = UUID()      // new id each time, so a repeated word starts un-flipped
        let wordId: String
    }

    private(set) var queue: [Card] = []
    /// Counts answered cards. Views use it to keep each card on a stable left/right side.
    private(set) var reviewCount = 0

    /// Drops cards whose bookmark is gone, and refills when empty.
    func sync(with words: [BookmarkedWords]) {
        let savedIds = Set(words.map(\.wordId))
        let before = queue.count
        queue.removeAll { !savedIds.contains($0.wordId) }
        // counts like a review, so the cards behind keep their left/right side
        reviewCount += before - queue.count
        refillIfEmpty(from: words)
    }

    /// The top card and the three behind it, matched to their words.
    func visibleCards(from words: [BookmarkedWords]) -> [(card: Card, word: BookmarkedWords)] {
        queue.prefix(4).compactMap { card in
            guard let word = words.first(where: { $0.wordId == card.wordId }) else { return nil }
            return (card, word)
        }
    }

    /// Records the answer (spaced repetition) and moves on to the next card.
    func review(_ card: Card, known: Bool, words: [BookmarkedWords]) {
        if let word = words.first(where: { $0.wordId == card.wordId }) {
            if known { word.markKnown() } else { word.markLearning() }
        }
        queue.removeAll { $0.id == card.id }
        reviewCount += 1
        refillIfEmpty(from: words)
    }

    func reviewedToday(in words: [BookmarkedWords]) -> Int {
        words.filter { word in
            guard let last = word.lastReviewDate else { return false }
            return Calendar.current.isDateInToday(last)
        }.count
    }

    private func refillIfEmpty(from words: [BookmarkedWords]) {
        guard queue.isEmpty else { return }
        let due = words.filter { $0.nextReviewDate <= Date() }
        // Due words first. If nothing is due, practise everything in random order.
        let next = due.isEmpty ? words.shuffled() : due
        queue = next.map { Card(wordId: $0.wordId) }
    }
}
