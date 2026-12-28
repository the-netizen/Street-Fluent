import SwiftUI

/// Gives its content the biggest flashcard that fits the free space,
/// so the screen never overflows on small phones and grows on iPad.
struct FittedCard<Content: View>: View {
    @ViewBuilder var content: (CGSize) -> Content

    var body: some View {
        GeometryReader { geo in
            content(cardSize(in: geo.size))
                .frame(width: geo.size.width, height: geo.size.height)
        }
    }

    private func cardSize(in space: CGSize) -> CGSize {
        let design = CGSize(width: 320, height: 420)   // size in Figma
        // the extra 48 leaves room for the cards peeking out on the sides
        let scale = min((space.width - 48) / design.width,
                        space.height / design.height,
                        1.4)                           // don't get huge on iPad
        return CGSize(width: max(0, design.width * scale),
                      height: max(0, design.height * scale))
    }
}
