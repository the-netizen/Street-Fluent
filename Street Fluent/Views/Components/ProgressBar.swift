import SwiftUI

/// Rounded bar that fills from the leading edge. `fraction` is 0...1.
struct ProgressBar: View {
    let fraction: Double

    var body: some View {
        GeometryReader { geo in
            Capsule()
                .fill(.white)
                .overlay(alignment: .leading) {
                    Capsule()
                        .fill(Color.sage)
                        .frame(width: geo.size.width * min(max(fraction, 0), 1))
                }
        }
        .frame(height: 10)
        .accessibilityHidden(true) // the text next to it already says the progress
    }
}

#Preview {
    ProgressBar(fraction: 0.45)
        .padding()
        .background(Color.slate)
}
