import SwiftUI
import PencilKit
import SwiftData

/// PencilKit-based writing canvas for the PracticeArea.
/// Replaces the old CGPoint-based canvas with native Apple Pencil support
/// and persistent drawing via WritingAttempt.
struct WritingCanvas: View {
    var viewModel: VideoViewModel
    @Binding var canvasView: PKCanvasView
    @Environment(\.modelContext) private var modelContext
    @Query private var writingAttempts: [WritingAttempt]

    var body: some View {
        PracticeCanvasRepresentable(canvasView: $canvasView)
            .onChange(of: viewModel.currentWord?.id, initial: true) { _, newId in
                loadDrawing(for: newId)
            }
    }

    // MARK: - Drawing persistence

    func saveCurrentDrawing() {
        guard let wordId = viewModel.currentWord?.id else { return }
        let data = canvasView.drawing.dataRepresentation()
        if let existing = writingAttempts.first(where: { $0.wordId == wordId }) {
            existing.drawingData = data
            existing.lastModified = Date()
        } else {
            modelContext.insert(WritingAttempt(wordId: wordId, drawingData: data))
        }
    }

    func undoStroke() {
        canvasView.undoManager?.undo()
    }

    func redoStroke() {
        canvasView.undoManager?.redo()
    }

    func eraseLastStroke() {
        var drawing = canvasView.drawing
        guard !drawing.strokes.isEmpty else { return }
        drawing.strokes.removeLast()
        canvasView.drawing = drawing
    }

    func clearCanvas() {
        canvasView.drawing = PKDrawing()
    }

    var hasStrokes: Bool {
        !canvasView.drawing.strokes.isEmpty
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
}

/// UIViewRepresentable for PKCanvasView in the PracticeArea.
/// Uses white ink on the dark road-colored background.
struct PracticeCanvasRepresentable: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.drawingPolicy = .anyInput
        canvasView.backgroundColor = .clear
        canvasView.isOpaque = false
        canvasView.tool = PKInkingTool(.pen, color: .white, width: 3)
        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {}
}

#Preview {
    @Previewable @State var canvas = PKCanvasView()
    ZStack {
        Color.road
        WritingCanvas(viewModel: VideoViewModel(video: PreviewData.sampleVideo), canvasView: $canvas)
    }
    .frame(height: 300)
    .modelContainer(for: WritingAttempt.self, inMemory: true)
}
