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

// MARK: - Drawing tool buttons

/// Pen and eraser side by side; the active tool is filled in.
struct PenEraserToggle: View {
    @Binding var isErasing: Bool
    var size: CGFloat = 48

    var body: some View {
        HStack(spacing: 0) {
            option("pencil.tip", label: AppStrings.pen, selectsEraser: false)
            option("eraser", label: AppStrings.eraser, selectsEraser: true)
        }
        .background(Color(.systemGray5), in: RoundedRectangle(cornerRadius: 12))
    }

    private func option(_ icon: String, label: String, selectsEraser: Bool) -> some View {
        let isSelected = isErasing == selectsEraser

        return Button {
            isErasing = selectsEraser
        } label: {
            Image(systemName: icon)
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .frame(width: size, height: size)
                .background(isSelected ? Color.slate : .clear,
                            in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Round yellow checkmark that saves the attempt.
struct DoneButton: View {
    var size: CGFloat = 48
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "checkmark")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.black)
                .frame(width: size, height: size)
                .background(Color.appAccent, in: Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(AppStrings.done)
    }
}

/// Rounded square button under the streaming screen's canvas.
/// `isOn` tints it, so you can see that a tool is switched on.
struct ToolButton: View {
    let icon: String
    let label: String                          // read out by VoiceOver
    var isOn = false
    var fill: Color = .slate.opacity(0.5)
    var iconColor: Color = .primary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title3.weight(.medium))
                .foregroundStyle(iconColor)
                .frame(maxWidth: 55)
                .frame(height: 55)
                .background(isOn ? Color.toolOn : fill, in: .rect(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
