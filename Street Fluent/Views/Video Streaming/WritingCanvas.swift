import SwiftUI
import SwiftData
import PencilKit

/// The one handwriting canvas, used by Vocabulary ▸ Writing and the Practice area.
/// It loads the saved attempt for `wordId`; the screen decides when to save.
struct WritingCanvas: View {
    let wordId: String
    let canvasView: PKCanvasView
    let ink: UIColor
    var isErasing = false

    @Environment(\.modelContext) private var modelContext

    var body: some View {
        GeometryReader { geo in
            PencilCanvas(canvasView: canvasView, ink: ink, isErasing: isErasing)
                .onChange(of: wordId, initial: true) {
                    let saved = WritingStore.load(wordId: wordId, canvasSize: geo.size,
                                                  in: modelContext)
                    canvasView.drawing = recolored(saved)
                }
                // rotation / resize: keep the strokes centred
                .onChange(of: geo.size) { old, new in
                    let shift = CGAffineTransform(translationX: (new.width - old.width) / 2,
                                                  y: (new.height - old.height) / 2)
                    canvasView.drawing = canvasView.drawing.transformed(using: shift)
                }
                // light/dark mode switched: repaint what's already there
                .onChange(of: ink) { canvasView.drawing = recolored(canvasView.drawing) }
        }
    }

    /// Repaints every stroke so it stays visible on this canvas's background.
    private func recolored(_ drawing: PKDrawing) -> PKDrawing {
        PKDrawing(strokes: drawing.strokes.map {
            PKStroke(ink: PKInk(.pen, color: ink), path: $0.path,
                     transform: $0.transform, mask: $0.mask)
        })
    }
}

/// UIKit's PKCanvasView wrapped for SwiftUI. Finger and Apple Pencil both draw.
private struct PencilCanvas: UIViewRepresentable {
    let canvasView: PKCanvasView
    let ink: UIColor
    let isErasing: Bool

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.drawingPolicy = .anyInput
        canvasView.backgroundColor = .clear
        canvasView.isOpaque = false
        // stops PencilKit inverting our ink colour in dark mode
        canvasView.overrideUserInterfaceStyle = .light
        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        uiView.tool = isErasing
            ? PKEraserTool(.vector)          // removes a whole stroke
            : PKInkingTool(.pen, color: ink, width: 4)
    }
}
