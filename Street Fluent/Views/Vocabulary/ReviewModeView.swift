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
                // takes whatever height is left between counter and buttons
                FittedCard { size in cardStack(size: size) }
                    .padding(.horizontal)

                // Forgot / I Know It buttons
                actionButtons
                    .padding(.bottom, 16)
            }
        }
    }

    // MARK: - Card stack

    private func cardStack(size: CGSize) -> some View {
        let cards = viewModel.visibleCards(from: words)

        return ZStack {
            ForEach(Array(cards.enumerated()), id: \.element.card.id) { depth, item in
                let isTop = depth == 0
                let side: CGFloat = (depth + viewModel.reviewCount) % 2 == 0 ? -1 : 1

                Group {
                    if isTop {
                        VocabFlashCard(word: item.word, isFlipped: isFlipped)
                    } else {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.cardBehind)
                            .overlay(RoundedRectangle(cornerRadius: 20)
                                .stroke(Color(.label).opacity(0.15), lineWidth: 1.5))
                    }
                }
                .frame(width: size.width, height: size.height)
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
                .background(Color.appAccent, in: Capsule())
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
                HStack {
                    SpeakerButton { WordSpeaker.shared.speak(word.word) }
                    Spacer()
                    BookmarkButton(isBookmarked: word.isBookmarked) {
                        toggleBookmark()
                    }
                }
                Spacer()
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.cardFront, in: .rect(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20)
            .stroke(Color(.label).opacity(0.15), lineWidth: 1.5))
        .contentShape(.rect(cornerRadius: 20))
        // fetch the example the first time the back of a card is opened
        .task(id: isFlipped) {
            guard isFlipped, word.exampleSentence.isEmpty || word.definitions.isEmpty else { return }
            if let details = await WordEnricher.details(wordId: word.wordId, word: word.word,
                                                        knownDefinitions: word.definitions,
                                                        in: modelContext) {
                WordEnricher.fill(word, from: details)
            }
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
