import SwiftUI
import SwiftData
import PencilKit

/// Writing mode: flashcard with a PencilKit canvas overlaying a ghost character.
/// Bottom toolbar: eye (toggle guide), undo, redo, erase stroke, done.
struct WritingModeView: View {
    @Bindable var viewModel: VocabularyViewModel
    let words: [BookmarkedWords]
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme

    @State private var showGuide = true
    @State private var canvasView = PKCanvasView()
    @State private var isErasing = false

    var body: some View {
        StudyDeck(deck: viewModel.deck, isEmpty: words.isEmpty) { size in
            // no onSwipe: a drag here has to draw, not move the card
            CardStack(cards: viewModel.deck.visibleCards(from: words),
                      reviewCount: viewModel.deck.reviewCount) { word, isTop in
                Group {
                    if isTop {
                        writingCard(for: word)
                    } else {
                        Color.clear.cardSurface(.cardBehind)
                    }
                }
                .frame(width: size.width, height: size.height)
            }
        } controls: {
            toolBar
        }
    }

    private func writingCard(for word: BookmarkedWords) -> some View {
        ZStack {
            // Ghost character centered in the full card
            if showGuide {
                Text(word.word)
                    .font(.system(size: 140))
                    .foregroundStyle(.primary.opacity(0.1))
                    .lineLimit(1)
                    .minimumScaleFactor(0.3)
            }

            // PencilKit canvas fills the card
            WritingCanvas(wordId: word.wordId, canvasView: canvasView,
                          ink: colorScheme == .dark ? .white : .black,
                          isErasing: isErasing)

            // Speaker + bookmark at top
            VStack {
                CardTopBar(text: word.word, isBookmarked: word.isBookmarked,
                           level: word.difficultyLevel) {
                    BookmarkStore.toggle(word, in: modelContext)
                }
                Spacer()
            }
            .padding(16)
        }
        .cardSurface()
    }

    // MARK: - Toolbar

    private var toolBar: some View {
        HStack(spacing: 10) {
            // Eye: toggle guide
            toolButton(icon: "eye", highlighted: showGuide) {
                showGuide.toggle()
            }

            // Undo
            toolButton(icon: "arrow.uturn.backward") {
                canvasView.undoManager?.undo()
            }

            // Redo
            toolButton(icon: "arrow.uturn.forward") {
                canvasView.undoManager?.redo()
            }

            // Pen / stroke eraser
            PenEraserToggle(isErasing: $isErasing)

            // Done: save and advance
            DoneButton(action: saveAndAdvance)
        }
        .buttonStyle(.plain)
    }

    private func toolButton(icon: String, highlighted: Bool = false,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.primary)
                .frame(width: 48, height: 48)
                .background(highlighted ? Color.sage.opacity(0.5) : Color(.systemGray5),
                            in: RoundedRectangle(cornerRadius: 12))
        }
    }

    // MARK: - Drawing persistence

    private func saveAndAdvance() {
        guard let top = viewModel.deck.visibleCards(from: words).first else { return }
        WritingStore.save(canvasView.drawing, wordId: top.word.wordId,
                          canvasSize: canvasView.bounds.size, in: modelContext)

        canvasView.drawing = PKDrawing()
        isErasing = false
        withAnimation(.cardSlide) {
            viewModel.deck.review(top.card, known: true, words: words)
        }
    }
}
