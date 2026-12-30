import SwiftUI
import SwiftData

/// Review mode: tall flashcards with SRS, tap to flip.
/// Front shows word + "tap to reveal". Back shows pronunciation,
/// definition, and example sentence with highlighted word.
struct ReviewModeView: View {
    @Bindable var viewModel: VocabularyViewModel
    let words: [BookmarkedWords]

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
        // if the top card leaves (un-bookmarked), the next one starts face up
        .onChange(of: viewModel.deck.queue.first?.id) { isFlipped = false }
    }

    // MARK: - Answering

    private func finishSwipe(_ card: FlashcardViewModel.Card, known: Bool) {
        $dragOffset.flingCard(known: known) {
            isFlipped = false
            withAnimation(.cardSlide) {
                viewModel.review(card, known: known, words: words)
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
    var onDelete: (() -> Void)? = nil     // nil = no Delete button on this card
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        ZStack {
            // Top to bottom: pronunciation, word, definition. The example sits at
            // the bottom. The pronunciation keeps its space on the front too,
            // so the word doesn't move on flip.
            VStack(spacing: 4) {
                Text(word.pronunciation.isEmpty ? " " : word.pronunciation)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .opacity(isFlipped ? 1 : 0)
                    .accessibilityHidden(!isFlipped)

                Text(word.word)
                    .font(.system(size: 72))
                    .lineLimit(1)
                    .minimumScaleFactor(0.3)
                    .padding(.horizontal, 8)

                if isFlipped {
                    Text(word.definitions.joined(separator: "; "))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)

                    Divider()
                        .padding(.horizontal, 16)
                        .padding(.vertical, 4)
                }

                Spacer(minLength: 0)     // pushes what follows to the bottom

                if !isFlipped {
                    Divider()
                        .padding(.horizontal, 24)
                        .padding(.bottom, 4)
                    Text(AppStrings.tapToReveal)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 8)
                } else {
                    if !word.exampleSentence.isEmpty {
                        exampleRow
                            .padding(.bottom, 8)
                    }
                    if let onDelete {
                        deleteButton(onDelete)
                    }
                }
            }
            .padding(.top, 52)

            // Speaker + bookmark overlaid at top
            VStack {
                CardTopBar(text: word.word, isBookmarked: word.isBookmarked,
                           level: word.difficultyLevel) {
                    BookmarkStore.toggle(word)
                }
                Spacer()
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .cardSurface()
        .contentShape(.rect(cornerRadius: 20))
        // fetch what's missing (level, example) as soon as the card is shown
        .task(id: word.wordId) {
            await WordEnricher.complete(word, in: modelContext)
        }
    }

    /// Small and grey on purpose: it shouldn't invite a tap.
    private func deleteButton(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(AppStrings.deleteWordConfirm, systemImage: "trash")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    /// One example sentence: speaker, then sentence, pronunciation and translation.
    /// (Its own view, so a second example can be added later.)
    private var exampleRow: some View {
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
