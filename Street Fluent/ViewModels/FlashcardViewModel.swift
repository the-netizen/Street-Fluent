import Foundation

/// The flashcard queue: decides which card comes next.
/// Used by Home's Daily review and by the Vocabulary tab.
/// (The swipe animation is in CardStack, the view.)
@Observable
final class FlashcardViewModel {
    /// A place in the queue. It stores the word's id, not the word itself:
    /// if a bookmark gets deleted, we never touch a deleted database object.
    struct Card: Identifiable {
        let id = UUID()      // new id each time, so a repeated word starts un-flipped
        let wordId: String
    }

    /// A card matched to its word, ready to draw.
    typealias VisibleCard = (card: Card, word: BookmarkedWords)

    private(set) var queue: [Card] = []
    /// Counts answered cards. Views use it to keep each card on a stable left/right side.
    private(set) var reviewCount = 0
    private var roundIds: Set<String> = []   // words in this round, answered or not
    private var knownIds: Set<String> = []   // words we saw at the last sync

    /// How many cards are in this round.
    var roundSize: Int { roundIds.count }

    /// Position in this round, for the "3 / 12" counter.
    var currentIndex: Int {
        queue.isEmpty ? 0 : roundSize - queue.count + 1
    }

    /// Keeps the queue in step with the bookmarked words: drops removed ones,
    /// adds newly bookmarked ones at the back, and refills when empty.
    func sync(with words: [BookmarkedWords]) {
        let savedIds = Set(words.map(\.wordId))
        let added = words.map(\.wordId).filter { !knownIds.contains($0) }
        knownIds = savedIds
        roundIds.formIntersection(savedIds)

        let before = queue.count
        queue.removeAll { !savedIds.contains($0.wordId) }
        reviewCount += before - queue.count   // counts like a review, so cards behind keep their side

        if queue.isEmpty {
            refillIfEmpty(from: words)
        } else {
            for id in added where !roundIds.contains(id) {
                queue.append(Card(wordId: id))
                roundIds.insert(id)
            }
        }
    }

    /// The top card and the three behind it.
    func visibleCards(from words: [BookmarkedWords]) -> [VisibleCard] {
        queue.prefix(4).compactMap { card in
            guard let word = words.first(where: { $0.wordId == card.wordId }) else { return nil }
            return (card, word)
        }
    }

    /// Makes this word the top card, e.g. after "Practice" in All words.
    func bringToFront(_ wordId: String) {
        if let index = queue.firstIndex(where: { $0.wordId == wordId }) {
            queue.insert(queue.remove(at: index), at: 0)
        } else {
            // already answered this round: add it again
            queue.insert(Card(wordId: wordId), at: 0)
            roundIds.insert(wordId)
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
        roundIds = Set(next.map(\.wordId))
    }
}
