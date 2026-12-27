import SwiftUI
import SwiftData
import PencilKit

/// Writing mode: flashcard with a PencilKit canvas overlaying a ghost character.
/// Bottom toolbar: eye (toggle guide), undo, redo, erase stroke, done.
struct WritingModeView: View {
    @Bindable var viewModel: VocabularyViewModel
    let words: [BookmarkedWords]
    @Environment(\.modelContext) private var modelContext

    @Query private var writingAttempts: [WritingAttempt]

    @State private var showGuide = true
    @State private var canvasView = PKCanvasView()

    private let cardWidth: CGFloat = 320
    private let cardHeight: CGFloat = 420
    private let peek: CGFloat = 30

    private var currentWord: BookmarkedWords? {
        viewModel.visibleCards(from: words).first?.word
    }

    var body: some View {
        if words.isEmpty {
            emptyState
        } else {
            VStack(spacing: 16) {
                Text("\(viewModel.currentIndex) / \(viewModel.totalCount)")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 12)

                cardStack
                    .padding(.horizontal)

                Spacer()

                toolBar
                    .padding(.bottom, 16)
            }
            .onChange(of: currentWord?.wordId, initial: true) { _, newId in
                loadDrawing(for: newId)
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
                        writingCard(for: item.word, isTop: true)
                    } else {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(.systemBackground))
                            .overlay(RoundedRectangle(cornerRadius: 20)
                                .stroke(Color(.label).opacity(0.15), lineWidth: 1.5))
                    }
                }
                .frame(width: cardWidth, height: cardHeight)
                .scaleEffect(isTop ? 1 : 0.92)
                .offset(x: isTop ? 0 : side * peek)
                .opacity(depth >= 3 ? 0 : 1)
                .allowsHitTesting(isTop)
                .zIndex(-Double(depth))
                .transition(.identity)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: cardHeight + 32)
    }

    private func writingCard(for word: BookmarkedWords, isTop: Bool) -> some View {
        ZStack(alignment: .top) {
            ZStack {
                if showGuide {
                    Text(word.word)
                        .font(.system(size: 120))
                        .foregroundStyle(.primary.opacity(0.1))
                        .lineLimit(1)
                        .minimumScaleFactor(0.3)
                }

                if isTop {
                    WritingCanvasRepresentable(canvasView: $canvasView)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack {
                SpeakerButton { WordSpeaker.shared.speak(word.word) }
                Spacer()
                BookmarkButton(isBookmarked: word.isBookmarked, action: {})
            }
            .padding(16)
        }
        .background(Color(.systemBackground), in: .rect(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20)
            .stroke(Color(.label).opacity(0.15), lineWidth: 1.5))
    }

    // MARK: - Toolbar

    private var toolBar: some View {
        HStack(spacing: 16) {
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

            // Erase last stroke
            toolButton(icon: "eraser") {
                eraseLastStroke()
            }

            // Done: save and advance
            Button {
                saveAndAdvance()
            } label: {
                Image(systemName: "checkmark")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.black)
                    .frame(width: 48, height: 48)
                    .background(Color.accentColor, in: Circle())
            }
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
        guard let word = currentWord else { return }
        saveDrawing(for: word.wordId)

        canvasView.drawing = PKDrawing()
        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
            if let top = viewModel.visibleCards(from: words).first {
                viewModel.review(top.card, known: true, words: words)
            }
        }
    }

    private func saveDrawing(for wordId: String) {
        let data = canvasView.drawing.dataRepresentation()
        if let existing = writingAttempts.first(where: { $0.wordId == wordId }) {
            existing.drawingData = data
            existing.lastModified = Date()
        } else {
            modelContext.insert(WritingAttempt(wordId: wordId, drawingData: data))
        }
    }

    private func loadDrawing(for wordId: String?) {
        guard let wordId else { return }
        if let attempt = writingAttempts.first(where: { $0.wordId == wordId }),
           let drawing = try? PKDrawing(data: attempt.drawingData) {
            canvasView.drawing = drawing
        } else {
            canvasView.drawing = PKDrawing()
        }
    }

    private func eraseLastStroke() {
        var drawing = canvasView.drawing
        guard !drawing.strokes.isEmpty else { return }
        drawing.strokes.removeLast()
        canvasView.drawing = drawing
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

// MARK: - PencilKit UIViewRepresentable

/// Wraps PKCanvasView for use in SwiftUI. Accepts finger and Apple Pencil input.
struct WritingCanvasRepresentable: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.drawingPolicy = .anyInput
        canvasView.backgroundColor = .clear
        canvasView.isOpaque = false
        canvasView.tool = PKInkingTool(.pen, color: .label, width: 4)
        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {}
}
