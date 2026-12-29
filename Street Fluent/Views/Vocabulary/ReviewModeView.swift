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


    var body: some View {
        StudyDeck(deck: viewModel.deck, isEmpty: words.isEmpty) { size in
            CardStack(cards: viewModel.deck.visibleCards(from: words),
                      reviewCount: viewModel.deck.reviewCount,
                      dragOffset: $dragOffset,
                      onSwipe: finishSwipe) { word, isTop in
                Group {
                    if isTop {
                        VocabFlashCard(word: word, isFlipped: isFlipped)
                            .onTapGesture {
                                withAnimation(.spring(response: 0.4)) { isFlipped.toggle() }
                            }
                    } else {
                        Color.clear.cardSurface(.cardBehind)
                    }
                }
                .frame(width: size.width, height: size.height)
            }
        } controls: {
            actionButtons
        }
    }

    // MARK: - Answering

    private func finishSwipe(_ card: FlashcardViewModel.Card, known: Bool) {
        $dragOffset.flingCard(known: known) {
            isFlipped = false
            withAnimation(.cardSlide) {
                viewModel.deck.review(card, known: known, words: words)
            }
        }
    }

    /// The buttons answer the top card, like a swipe.
    private func answerTopCard(known: Bool) {
        if let top = viewModel.deck.visibleCards(from: words).first {
            finishSwipe(top.card, known: known)
        }
    }

    // MARK: - Buttons

    private var actionButtons: some View {
        HStack(spacing: 24) {
            Button {
                answerTopCard(known: false)
            } label: {
                Label(AppStrings.vocabForgot, systemImage: "arrow.counterclockwise")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.primary)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color(.systemGray5), in: Capsule())
            }

            Button {
                answerTopCard(known: true)
            } label: {
                HStack(spacing: 6) {
                    Text(AppStrings.vocabIKnowIt)
                    Image(systemName: "arrow.right")
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.black)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.appAccent, in: Capsule())
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Vocabulary flashcard (tall, with example sentence)

struct VocabFlashCard: View {
    let word: BookmarkedWords
    var isFlipped: Bool = false
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        ZStack {
            // Main word — always centered, same size on both sides
            Text(word.word)
                .font(.system(size: 72))
                .lineLimit(1)
                .minimumScaleFactor(0.3)
                .padding(.horizontal, 8)

            // Front overlay: "tap to reveal" below the word
            if !isFlipped {
                VStack {
                    Spacer()
                    Divider()
                        .padding(.horizontal, 24)
                        .padding(.bottom, 4)
                    Text(AppStrings.tapToReveal)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.bottom, 16)
            }

            // Back overlay: pronunciation above, definition + example below
            if isFlipped {
                VStack(spacing: 4) {
                    if !word.pronunciation.isEmpty {
                        Text(word.pronunciation)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(.top, 52)

                VStack(spacing: 4) {
                    Spacer()

                    Text(word.definitions.joined(separator: "; "))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)

                    if !word.exampleSentence.isEmpty {
                        Divider()
                            .padding(.horizontal, 16)
                            .padding(.vertical, 4)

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
                }
                .padding(.bottom, 8)
            }

            // Speaker + bookmark overlaid at top
            VStack {
                CardTopBar(text: word.word, isBookmarked: word.isBookmarked) {
                    BookmarkStore.toggle(word, in: modelContext)
                }
                Spacer()
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .cardSurface()
        .contentShape(.rect(cornerRadius: 20))
        // fetch the example the first time the back of a card is opened
        .task(id: isFlipped) {
            if isFlipped { await WordEnricher.complete(word, in: modelContext) }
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
}
