import PencilKit
import SwiftData

/// Saves and restores handwriting, shared by both writing canvases.
/// Strokes are stored relative to the canvas centre at a standard size,
/// so a word written on one screen fits any other canvas.
enum WritingStore {
    private static let referenceSide: CGFloat = 300

    static func save(_ drawing: PKDrawing, wordId: String,
                     canvasSize: CGSize, in context: ModelContext) {
        let side = min(canvasSize.width, canvasSize.height)
        guard side > 0 else { return }

        // move the centre to (0,0), then scale to the reference size
        let toStored = CGAffineTransform(translationX: -canvasSize.width / 2,
                                         y: -canvasSize.height / 2)
            .concatenating(CGAffineTransform(scaleX: referenceSide / side,
                                             y: referenceSide / side))
        let data = drawing.transformed(using: toStored).dataRepresentation()

        if let existing = attempt(for: wordId, in: context) {
            existing.drawingData = data
            existing.lastModified = Date()
            existing.isNormalized = true
        } else {
            context.insert(WritingAttempt(wordId: wordId, drawingData: data))
        }
    }

    static func load(wordId: String, canvasSize: CGSize,
                     in context: ModelContext) -> PKDrawing {
        guard let saved = attempt(for: wordId, in: context),
              let drawing = try? PKDrawing(data: saved.drawingData) else { return PKDrawing() }

        // drawings saved by the older code are already in canvas coordinates
        guard saved.isNormalized else { return drawing }

        let scale = min(canvasSize.width, canvasSize.height) / referenceSide
        let toCanvas = CGAffineTransform(scaleX: scale, y: scale)
            .concatenating(CGAffineTransform(translationX: canvasSize.width / 2,
                                             y: canvasSize.height / 2))
        return drawing.transformed(using: toCanvas)
    }

    private static func attempt(for wordId: String, in context: ModelContext) -> WritingAttempt? {
        let query = FetchDescriptor<WritingAttempt>(predicate: #Predicate { $0.wordId == wordId })
        return try? context.fetch(query).first
    }
}
