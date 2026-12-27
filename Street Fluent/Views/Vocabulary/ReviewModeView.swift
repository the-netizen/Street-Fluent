import SwiftUI
import SwiftData

/// Review mode: tall flashcards with SRS, tap to flip.
/// Front shows word + "tap to reveal". Back shows pronunciation,
/// definition, and example sentence with highlighted word.
struct ReviewModeView: View {
    @Bindable var viewModel: VocabularyViewModel
    let words: [BookmarkedWords]
    @Environment(\.modelContext) private var modelContext

    @State private var dragOffset: CGSize = .zero
    @State private var isFlipped = false

    private let cardWidth: CGFloat = 320
    private let cardHeight: CGFloat = 420
    private let swipeThreshold: CGFloat = 100
    private let peek: CGFloat = 30

    var body: some View {
        if words.isEmpty {
            emptyState
        } else {
            VStack(spacing: 16) {
                // Counter: "3 / 19"
                Text("\(viewModel.currentIndex) / \(viewModel.totalCount)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 12)

                // Card stack
                cardStack
                    .padding(.horizontal)

                Spacer()

                // Forgot / I Know It buttons
                actionButtons
                    .padding(.bottom, 16)
            }
        }
    }

    // MARK: - Card stack

    private var cardStack: some View {
        let cards = viewModel.visibleCards(from: words)

        return ZStack {
            ForEach(Array(cards.enumerated()), id: \.element.card.id) { depth, item in
                let isTop = depth == 0
                let side: CGFloat = (depth + viewModel.reviewCount) % 2 == 0 ? -1 : 1

                Group {
                    if isTop {
                        VocabFlashCard(word: item.word, isFlipped: isFlipped)
                    } else {
                        // Peek cards: blank card with just border
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(.systemBackground))
                            .overlay(RoundedRectangle(cornerRadius: 20)
                                .stroke(Color(.label).opacity(0.15), lineWidth: 1.5))
                    }
                }
                .frame(width: cardWidth, height: cardHeight)
                .scaleEffect(isTop ? 1 : 0.92)
                .offset(x: isTop ? dragOffset.width : side * peek,
                        y: isTop ? dragOffset.height : 0)
                .rotationEffect(.degrees(isTop ? Double(dragOffset.width) / 20 : 0))
                .opacity(depth >= 3 ? 0 : 1)
                .allowsHitTesting(isTop)
                .zIndex(-Double(depth))
                .transition(.identity)
                .gesture(swipeGesture(for: item.card), including: isTop ? .all : .none)
                .onTapGesture {
                    if isTop {
                        withAnimation(.spring(response: 0.4)) { isFlipped.toggle() }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: cardHeight + 32)
    }

    // MARK: - Swipe

    private func swipeGesture(for card: VocabularyViewModel.Card) -> some Gesture {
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

    private func finishSwipe(_ card: VocabularyViewModel.Card, known: Bool) {
        withAnimation(.easeOut(duration: 0.2)) {
            dragOffset = CGSize(width: known ? 500 : -500, height: 0)
        } completion: {
            dragOffset = .zero
            isFlipped = false
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                viewModel.review(card, known: known, words: words)
            }
        }
    }

    // MARK: - Buttons

    private var actionButtons: some View {
        HStack(spacing: 24) {
            Button {
                if let top = viewModel.visibleCards(from: words).first {
                    finishSwipe(top.card, known: false)
                }
            } label: {
                Label(AppStrings.vocabForgot, systemImage: "arrow.counterclockwise")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color(.systemGray5), in: Capsule())
            }

            Button {
                if let top = viewModel.visibleCards(from: words).first {
                    finishSwipe(top.card, known: true)
                }
            } label: {
                HStack(spacing: 6) {
                    Text(AppStrings.vocabIKnowIt)
                    Image(systemName: "arrow.right")
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.black)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.accentColor, in: Capsule())
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(spacing: 16) {
            Text("0 / 0")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 12)

            Spacer()

            Text(AppStrings.vocabNoWordsYet)
                .font(.title3.weight(.medium))
            Text(AppStrings.vocabNoWordsHint)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Spacer()
        }
    }
}

// MARK: - Vocabulary flashcard (tall, with example sentence)

struct VocabFlashCard: View {
    let word: BookmarkedWords
    var isFlipped: Bool = false
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        ZStack(alignment: .top) {
            // Card content centered in full card area
            if isFlipped {
                backContent
            } else {
                frontContent
            }

            // Speaker + bookmark overlaid at top
            HStack {
                SpeakerButton { WordSpeaker.shared.speak(word.word) }
                Spacer()
                BookmarkButton(isBookmarked: word.isBookmarked) {
                    toggleBookmark()
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground), in: .rect(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20)
            .stroke(Color(.label).opacity(0.15), lineWidth: 1.5))
        .contentShape(.rect(cornerRadius: 20))
    }

    // MARK: - Front

    private var frontContent: some View {
        VStack(spacing: 0) {
            Spacer()

            Text(word.word)
                .font(.system(size: 56))
                .lineLimit(1)
                .minimumScaleFactor(0.3)

            Divider()
                .padding(.horizontal, 24)
                .padding(.vertical, 8)

            Text(AppStrings.tapToReveal)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Spacer()
        }
    }

    // MARK: - Back (pronunciation, definition, example)

    private var backContent: some View {
        VStack(spacing: 4) {
            Spacer()

            if !word.pronunciation.isEmpty {
                Text(word.pronunciation)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Text(word.word)
                .font(.system(size: 48))
                .lineLimit(1)
                .minimumScaleFactor(0.3)
                .padding(.bottom, 4)

            Text(word.definitions.joined(separator: "; "))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(3)

            // Example sentence
            if !word.exampleSentence.isEmpty {
                Divider()
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)

                HStack(alignment: .top, spacing: 8) {
                    SpeakerButton {
                        WordSpeaker.shared.speak(word.exampleSentence)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        highlightedExample
                            .font(.callout)

                        if !word.examplePronunciation.isEmpty {
                            Text(word.examplePronunciation)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        if !word.exampleTranslation.isEmpty {
                            Text(word.exampleTranslation)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Spacer()
        }
    }

    /// Highlights the word inside the example sentence with a yellow background.
    private var highlightedExample: Text {
        let sentence = word.exampleSentence
        let target = word.word

        guard let range = sentence.range(of: target) else {
            return Text(sentence)
        }

        let before = String(sentence[sentence.startIndex..<range.lowerBound])
        let match = String(sentence[range])
        let after = String(sentence[range.upperBound..<sentence.endIndex])

        return Text(before) +
            Text(match).bold().foregroundColor(.orange) +
            Text(after)
    }

    private func toggleBookmark() {
        word.isBookmarked.toggle()
        if !word.isBookmarked && !word.isCustom {
            PopupCenter.shared.confirm(ConfirmationRequest(
                title: AppStrings.removeBookmarkTitle,
                message: AppStrings.removeBookmarkMessage,
                confirmTitle: AppStrings.removeBookmarkConfirm,
                cancelTitle: AppStrings.removeBookmarkKeep,
                onConfirm: { modelContext.delete(word) }
            ))
            word.isBookmarked = true
        }
    }
}
