import SwiftUI

struct Waveform: View {
    let levels: [CGFloat] // array of 0.0-1.0. each level = 1 bar
    let isRecording: Bool // to toggle scroll/full view
    var playbackProgress: CGFloat  // what is being played/replayed
    
    var onDrag: ((CGFloat) -> Void)?
    var onTap: () -> Void

    private let barWidth: CGFloat = 5
    private let barSpacing: CGFloat = 4
    
    var body: some View {
        GeometryReader { geo in
            if isRecording {
                // scrolling
                recordingWaveform(in: geo)
            } else {
                // playback
                playbackWaveform(in: geo)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { onTap() }
    } //geoReader
    
    private func recordingWaveform(in geo: GeometryProxy) -> some View {
        let visibleLevels = levels.suffix(maxBars(in: geo))   // the latest ones

        return HStack(alignment: .center, spacing: barSpacing) {
            // loop thru all audiolevels
            ForEach(Array(visibleLevels.enumerated()), id: \.offset) { _, level in
                bar(level, in: geo)
            }
        }
        .frame(width: geo.size.width, height: geo.size.height, alignment: .trailing)
    }

    private func playbackWaveform(in geo: GeometryProxy) -> some View {
        // squeeze the whole recording into the bars that fit
        let count = min(levels.count, maxBars(in: geo))
        let visibleLevels = (0..<count).map { levels[$0 * levels.count / count] }

        return HStack(alignment: .center, spacing: barSpacing) {
            ForEach(Array(visibleLevels.enumerated()), id: \.offset) { index, level in
                let isPlayed = CGFloat(index) / CGFloat(max(count, 1)) <= playbackProgress

                // nothing played yet: show every bar solid
                bar(level, in: geo)
                    .opacity(isPlayed || playbackProgress == 0 ? 1 : 0.3)
            }
        }
        .frame(width: geo.size.width, height: geo.size.height)
        .contentShape(Rectangle())
        // Drag gesture for scrubbing
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    // Convert finger position to 0.0-1.0 progress
                    let progress = min(max(value.location.x / geo.size.width, 0), 1)
                    onDrag?(progress)
                }
        )
    }

    private func maxBars(in geo: GeometryProxy) -> Int {
        max(Int(geo.size.width / (barWidth + barSpacing)), 0)
    }

    /// Height follows the loudness (0...1); silence still shows a tiny bar.
    private func bar(_ level: CGFloat, in geo: GeometryProxy) -> some View {
        Capsule()
            .fill(Color.primary)
            .frame(width: barWidth,
                   height: max(4, min(level * 1.2, 1) * geo.size.height))
    }
}

#Preview("Recording") {
    ZStack {
        Color.screenBackground
        Waveform(
            levels: [0.1, 0.3, 0.8, 0.6, 0.9, 0.4, 0.7, 0.2, 0.5, 0.8,
                     0.3, 0.6, 0.4, 0.9, 0.2, 0.7, 0.5, 0.1, 0.8, 0.6],
            isRecording: true,
            playbackProgress: 0,
            onDrag: { progress in
                print("Dragged to progress: \(progress)")
            },
            onTap: {
                print("Waveform tapped")
            }
        )
        .frame(height: 150)
        .padding(.horizontal, 20)
    }
}
