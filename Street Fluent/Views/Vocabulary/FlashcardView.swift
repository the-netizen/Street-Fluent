import SwiftUI
import SwiftData

/// Daily review: swipe right if you know the word, left if you forgot it.
struct FlashcardView: View {
    @Query(sort: \BookmarkedWords.dateBookmarked, order: .reverse)
    private var allBookmarks: [BookmarkedWords]
    @Environment(\.modelContext) private var modelContext

    @State private var viewModel = FlashcardViewModel()
    @State private var dragOffset: CGSize = .zero
    private var settings = AppSettings.shared

    private let cardWidth: CGFloat = 286
    private let cardHeight: CGFloat = 220
    private let swipeThreshold: CGFloat = 100
    private let peek: CGFloat = 40   // sideways shift per step behind the top card

    private var words: [BookmarkedWords] {
        allBookmarks.filter { $0.belongs(to: settings.selectedLanguage) }
    }

    var body: some View {
        VStack(spacing: 12) {
            SectionHeader(
                title: AppStrings.dailyReview,
                detail: "\(viewModel.reviewedToday(in: words))/\(words.count)"
            )

            if words.isEmpty {
                emptyState
            } else {
                cardStack
            }
        }
        .onChange(of: words.map(\.wordId), initial: true) {
            // animated so cards slide into place if a bookmark is deleted
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                viewModel.sync(with: words)
            }
        }
    }

    // MARK: - Card stack

    private var cardStack: some View {
        let cards = viewModel.visibleCards(from: words)

        return ZStack {
            // Every card is a real FlashCard placed by its depth in the queue.
            // Changing the queue just moves each card to its new slot, so one
            // spring animation gives the sliding effect.
            ForEach(Array(cards.enumerated()), id: \.element.card.id) { depth, item in
                let isTop = depth == 0
                // depth + reviewCount never changes for a card, so its side never flips
                let side: CGFloat = (depth + viewModel.reviewCount) % 2 == 0 ? -1 : 1

                FlashCard(word: item.word) { askToRemove(item.word) }
                    .frame(width: cardWidth, height: cardHeight)
                    // waiting cards are slightly dimmed, like the grey cards in the design
                    .overlay(RoundedRectangle(cornerRadius: 20)
                        .fill(Color.black.opacity(isTop ? 0 : 0.07)))
                    .scaleEffect(isTop ? 1 : 0.92)
                    .offset(x: isTop ? dragOffset.width : side * peek,
                            y: isTop ? dragOffset.height : 0)
                    .rotationEffect(.degrees(isTop ? Double(dragOffset.width) / 20 : 0))
                    .opacity(depth >= 3 ? 0 : 1)        // 4th card only waits off-stage
                    .allowsHitTesting(isTop)
                    .zIndex(-Double(depth))
                    .transition(.identity)
                    .gesture(swipeGesture(for: item.card), including: isTop ? .all : .none)
                    .accessibilityHidden(!isTop)
                    .accessibilityAction(named: AppStrings.iKnowIt) { if isTop { finishSwipe(item.card, known: true) } }
                    .accessibilityAction(named: AppStrings.iForgotIt) { if isTop { finishSwipe(item.card, known: false) } }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: cardHeight + 32)
        .overlay(alignment: .leading) {
            swipeHint(AppStrings.forgot, color: .red, amount: -dragOffset.width)
        }
        .overlay(alignment: .trailing) {
            swipeHint(AppStrings.known, color: .green, amount: dragOffset.width)
        }
    }

    private func swipeGesture(for card: FlashcardViewModel.Card) -> some Gesture {
        DragGesture(minimumDistance: 20)
            .onChanged { value in
                dragOffset = CGSize(width: value.translation.width,
                                    height: value.translation.height * 0.3)
            }
            .onEnded { value in
                if abs(value.translation.width) > swipeThreshold {
                    finishSwipe(card, known: value.translation.width > 0)
                } else {
                    withAnimation(.spring(response: 0.3)) { dragOffset = .zero }
                }
            }
    }

    private func finishSwipe(_ card: FlashcardViewModel.Card, known: Bool) {
        // 1) fly the top card off screen
        withAnimation(.easeOut(duration: 0.2)) {
            dragOffset = CGSize(width: known ? 500 : -500, height: 0)
        } completion: {
            // 2) remove it and slide the next card into the centre in one spring
            dragOffset = .zero
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                viewModel.review(card, known: known, words: words)
            }
        }
    }

    /// Asks first; the word is only deleted if the user confirms.
    private func askToRemove(_ word: BookmarkedWords) {
        PopupCenter.shared.confirm(ConfirmationRequest(
            title: AppStrings.removeBookmarkTitle,
            message: AppStrings.removeBookmarkMessage,
            confirmTitle: AppStrings.removeBookmarkConfirm,
            cancelTitle: AppStrings.removeBookmarkKeep,
            onConfirm: { unbookmark(word) }
        ))
    }

    /// Deleting the bookmark removes the word from the deck; sync() drops its card.
    private func unbookmark(_ word: BookmarkedWords) {
        withAnimation { modelContext.delete(word) }
    }

    private func swipeHint(_ text: String, color: Color, amount: CGFloat) -> some View {
        Text(text)
            .font(.headline)
            .foregroundStyle(color)
            .padding(8)
            .background(color.opacity(0.15), in: .rect(cornerRadius: 8))
            .padding(.horizontal, 16)
            .opacity(Double(max(0, amount - 20)) / 80)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    // MARK: - Empty state

    private var emptyState: some View {
        ZStack {
            ForEach(0..<2, id: \.self) { index in
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.cardBehind)
                    .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.primary.opacity(0.1), lineWidth: 1))
                    .frame(width: cardWidth, height: cardHeight - 16)
                    .offset(x: (index == 0 ? -1 : 1) * peek, y: 4)
                    .shadow(color: .black.opacity(0.08), radius: 1, y: 2)
                    .zIndex(-Double(index))
                    .accessibilityHidden(true)
            }

            VStack(spacing: 4) {
                HStack {
                    SpeakerButton(action: {})
                    Spacer()
                    BookmarkButton(isBookmarked: false, action: {})
                }

                Spacer()

                Text(AppStrings.noWordsSaved)
                    .font(.title2.weight(.medium))

                Divider()
                    .padding(.horizontal, 24)

                Text(AppStrings.bookmarkHint)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Spacer()
            }
            .padding(16)
            .frame(width: cardWidth, height: cardHeight)
            .background(Color.cardFront, in: .rect(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.primary.opacity(0.15), lineWidth: 1))
            .shadow(color: .black.opacity(0.15), radius: 2, y: 3)
        }
        .frame(maxWidth: .infinity)
        .frame(height: cardHeight + 32)
    }
}

// MARK: - Single flashcard

/// Tap to flip between front (word only) and back (word + pinyin + definition).
/// The word stays at the same vertical position on both sides.
struct FlashCard: View {
    let word: BookmarkedWords
    var onBookmarkTap: () -> Void = {}
    @State private var isFlipped = false
    @ScaledMetric(relativeTo: .largeTitle) private var wordSize: CGFloat = 56

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                SpeakerButton { WordSpeaker.shared.speak(word.word) }
                Spacer()
                BookmarkButton(isBookmarked: true, action: onBookmarkTap)
            }

            Spacer()

            // Always reserve pinyin height so the word doesn't shift on flip
            Text(isFlipped && !word.pronunciation.isEmpty ? word.pronunciation : " ")
                .font(.callout)
                .foregroundStyle(.secondary)
                .opacity(isFlipped && !word.pronunciation.isEmpty ? 1 : 0)

            Text(word.word)
                .font(.system(size: wordSize))
                .lineLimit(1)
                .minimumScaleFactor(0.3)

            Divider()
                .padding(.horizontal, 24)
                .padding(.vertical, 4)

            if isFlipped {
                Text(word.definitions.joined(separator: "; "))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            } else {
                Text(AppStrings.tapToReveal)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.cardFront, in: .rect(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color(.label).opacity(0.85), lineWidth: 1))
        .shadow(color: .black.opacity(0.15), radius: 2, y: 3)
        .contentShape(.rect(cornerRadius: 20))
        .onTapGesture {
            withAnimation(.spring(response: 0.4)) { isFlipped.toggle() }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Reusable buttons

/// Circle button with a speaker icon.
struct SpeakerButton: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "speaker.wave.2")
                .font(.body)
                .foregroundStyle(Color(.label))
                .frame(width: 36, height: 36)
                .background(Color(.systemGray5), in: Circle())
        }
        .accessibilityLabel(AppStrings.speakWord)
    }
}

/// Bookmark toggle button.
struct BookmarkButton: View {
    var isBookmarked: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                .font(.body)
                .foregroundStyle(Color(.label))
                .frame(width: 36, height: 36)
        }
        .accessibilityLabel(AppStrings.bookmark)
        .accessibilityAddTraits(isBookmarked ? .isSelected : [])
    }
}

#Preview("With words") {
    let container = try! ModelContainer(
        for: BookmarkedWords.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let samples = [
        ("zh_ni3hao3", "你好", "nǐ hǎo", ["hello", "hi"]),
        ("zh_pisa4", "披萨", "pī sà", ["pizza"]),
        ("zh_sheng1", "生", "shēng", ["to grow", "to live", "to arise"])
    ]
    for (id, word, pinyin, definitions) in samples {
        let vocabulary = Vocabulary(id: id, word: word, pinyin: pinyin,
                                    definitions: definitions, level: .beginner)
        container.mainContext.insert(BookmarkedWords(from: vocabulary))
    }
    return FlashcardView().modelContainer(container)
}

#Preview("Empty") {
    FlashcardView().modelContainer(for: BookmarkedWords.self, inMemory: true)
}
