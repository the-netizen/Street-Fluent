import SwiftUI

extension View {
    /// Stops content stretching edge to edge on iPad: caps the width and centres it.
    /// On iPhone the screen is narrower than the cap, so nothing changes.
    func readableWidth(_ maxWidth: CGFloat = 700) -> some View {
        frame(maxWidth: maxWidth)
            .frame(maxWidth: .infinity)
    }
}
