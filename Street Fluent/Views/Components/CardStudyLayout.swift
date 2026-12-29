import SwiftUI

/// Counter, card and controls packed toward the top, leaving free space below
/// so the card and buttons sit comfortably under the thumb.
/// Shared by Review and Writing.
struct CardStudyLayout<Card: View, Controls: View>: View {
    let counter: String
    @ViewBuilder var card: (CGSize) -> Card
    @ViewBuilder var controls: Controls

    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        VStack(spacing: 0) {
            Text(counter)
                .font(.headline)
                .foregroundStyle(.secondary)

            FittedCard(content: card)
                .padding(.horizontal)
                .frame(maxHeight: sizeClass == .regular ? 580 : 420)   // iPad : iPhone
                .padding(.top, 12)
                .layoutPriority(1)     // the card gets the space before the gap below

            controls
                .padding(.top, 20)

            Spacer(minLength: 48)      // breathing room above the tab bar
        }
    }
}
