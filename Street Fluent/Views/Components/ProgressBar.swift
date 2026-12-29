import SwiftUI

/// Thin rounded bar that fills from the leading edge. `fraction` is 0...1.
struct ProgressBar: View {
    let fraction: Double

    var body: some View {
        GeometryReader { geo in
            Capsule()
                .fill(.white)
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(Color.tangerine)
                        .frame(width: geo.size.width * min(max(fraction, 0), 1))
                }
        }
        .frame(height: 4)
        .accessibilityHidden(true) // the text next to it already says the progress
    }
}

/// Bottom strip of a video thumbnail: progress on the left, duration on the right.
/// Shared by the Home and Videos cards so they line up the same way.
struct ThumbnailFooter<Badge: View>: View {
    let fraction: Double?        // nil = no bar
    @ViewBuilder var badge: Badge

    var body: some View {
        HStack(spacing: 6) {
            if let fraction {
                ProgressBar(fraction: fraction)
            } else {
                Spacer()         // keeps the duration on the right
            }
            badge
        }
    }
}

#Preview {
    ThumbnailFooter(fraction: 0.45) { Text("0:47") }
        .padding()
        .background(Color.slate)
}
