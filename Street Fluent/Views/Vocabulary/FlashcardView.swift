import SwiftUI
import SwiftData

/// Daily review: swipe right if you know the word, left if you forgot it.
/// This file only draws and animates. FlashcardViewModel picks the cards.
struct FlashcardView: View {
    @Query(sort: \BookmarkedWords.dateBookmarked, order: .reverse)
    private var allBookmarks: [BookmarkedWords]

    @State private var viewModel = FlashcardViewModel()
    @State private var dragOffset: CGSize = .zero
    private var settings = AppSettings.shared

    private let cardHeight: CGFloat = 186
    private let swipeThreshold: CGFloat = 100

    // Only review words from the language chosen on Home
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
        // Runs on first appear, and whenever a word is added, removed or the language changes
        .onChange(of: words.map(\.wordId), initial: true) {
            viewModel.sync(with: words)
        }
    }

    // ----- Cards

    private var cardStack: some View {
        let cards = viewModel.visibleCards(from: words)

        return ZStack {
            CardBehind(color: .cardBehind)

            // Reversed so the first card is drawn last, on top
            ForEach(cards.reversed(), id: \.card.id) { card, word in
                let isTop = card.id == cards.first?.card.id

                FlashCard(word: word)
                    .frame(width: 286, height: cardHeight)
                    .offset(isTop ? dragOffset : .zero)
                    .rotationEffect(isTop ? .degrees(Double(dragOffset.width) / 20) : .zero)
                    .gesture(isTop ? swipeGesture(for: card) : nil)
                    .allowsHitTesting(isTop)
                    .accessibilityHidden(!isTop)
                    // VoiceOver users can't swipe the card, so give them actions
                    .accessibilityAction(named: AppStrings.iKnowIt) { finishSwipe(card, known: true) }
                    .accessibilityAction(named: AppStrings.iForgotIt) { finishSwipe(card, known: false) }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: cardHeight)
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

    /// Slide the card off screen first, then ask the view model for the next one.
    private func finishSwipe(_ card: FlashcardViewModel.Card, known: Bool) {
        withAnimation(.easeOut(duration: 0.2)) {
            dragOffset = CGSize(width: known ? 500 : -500, height: 0)
        } completion: {
            viewModel.review(card, known: known, words: words)
            dragOffset = .zero
        }
    }

    private func swipeHint(_ text: String, color: Color, amount: CGFloat) -> some View {
        Text(text)
            .font(.headline)
            .foregroundStyle(color)
            .padding(8)
            .background(color.opacity(0.15), in: .rect(cornerRadius: 8))
            .padding(.horizontal, 16)
            .opacity(Double(max(0, amount - 20)) / 80) // fades in as you drag
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    // ----- Nothing saved yet

    private var emptyState: some View {
        ZStack {
            CardBehind(color: .slate)

            VStack(spacing: 16) {
                Text(AppStrings.noWordsSaved)
                    .font(.title)
                Text(AppStrings.bookmarkHint)
                    .font(.subheadline)
                    .opacity(0.8)
            }
            .multilineTextAlignment(.center)
            .foregroundStyle(.white)
            .padding(12)
            .frame(width: 286)
            .frame(minHeight: cardHeight)
            .cardStyle(color: .jeans)
        }
        .frame(maxWidth: .infinity)
    }
}

/// The wider, shorter card peeking out on both sides.
private struct CardBehind: View {
    let color: Color

    var body: some View {
        Color.clear
            .frame(width: 332, height: 154)
            .cardStyle(color: color)
            .accessibilityHidden(true)
    }
}

private extension View {
    /// Rounded background with a thin outline, shared by every card here.
    func cardStyle(color: Color) -> some View {
        self
            .background(color, in: .rect(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.primary, lineWidth: 1))
            .shadow(color: .black.opacity(0.15), radius: 2, y: 3)
    }
}

/// One card. Tap to flip between the word and its meaning.
struct FlashCard: View {
    let word: BookmarkedWords
    @State private var isFlipped = false
    @ScaledMetric(relativeTo: .largeTitle) private var wordSize: CGFloat = 70 // grows with the user's text size

    var body: some View {
        Group {
            if isFlipped { back } else { front }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .cardStyle(color: .cardFront)
        .contentShape(.rect(cornerRadius: 20))
        .onTapGesture {
            withAnimation(.spring(response: 0.4)) { isFlipped.toggle() }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private var front: some View {
        VStack(spacing: 8) {
            Text(word.word)
                .font(.system(size: wordSize))
                .lineLimit(1)
                .minimumScaleFactor(0.3) // long words shrink instead of being cut off
            Text(AppStrings.tapToReveal)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var back: some View {
        VStack(spacing: 8) {
            Text(word.word)
                .font(.title)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text(word.pinyin)
                .font(.title3)
                .foregroundStyle(.secondary)
            ScrollView {
                VStack(spacing: 4) {
                    ForEach(word.definitions, id: \.self) { Text($0) }
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

#Preview("With words") {
    // In-memory database, so the preview never touches real data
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
