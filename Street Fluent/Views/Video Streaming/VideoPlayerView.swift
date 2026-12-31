import SwiftUI
import AVKit
import SwiftData

struct VideoPlayerView: View {
    var viewModel: VideoViewModel
    
    var body: some View {
        VStack(spacing: 0){
            
            // Video player
            if let player = viewModel.player {
                ZStack {
                    VideoLayerView(player: player)
                        .aspectRatio(16/9, contentMode: .fit)
                    if viewModel.isBuffering {
                        ProgressView()
                            .tint(Color(.systemBackground))
                    }
                }
            } else {
                Rectangle()
                    .fill(Color.black.opacity(0.85))
                    .aspectRatio(16/9, contentMode: .fit)
                    .overlay {
                        ProgressView().tint(.white)
                    }
            }

            Divider().overlay(Color.outline)

            // one segment per sentence
            DialogueProgressBar(viewModel: viewModel)
                .padding(10)

            Divider().overlay(Color.outline)
            
            // Subtitle row
            HStack(spacing: 4) {
                ForEach(Array(viewModel.currentWords.enumerated()), id: \.offset) { index, word in
                    Button {
                        viewModel.toggleSelection(of: word)
                    } label: {
                        Text(word.word)
                            .font(.title3)
                            .kerning(1)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .foregroundStyle(.primary)
                            .background(highlight(for: word, at: index),
                                        in: .rect(cornerRadius: 5))
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 5)
            .padding(.top, 18)
            
            // Translation row / dictionary popup
            ZStack(alignment: .center) {
                Text(viewModel.currentTranslation)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(10)
                
                if let word = viewModel.selectedWord {
                    DictionaryPopup(word: word)
                    .id(word.id)
                    .frame(height: 59)
                }
            }
            .frame(height: 68)
            .padding(.top, 4)
            .padding(.bottom, 10)
            .contentShape(Rectangle())
            .onTapGesture {
                viewModel.selectedWord = nil
            }
                
        }
        .clipShape(.rect(cornerRadius: 20))   // rounds the video's top corners
        .cardSurface(border: .outline, lineWidth: 2)
        .padding(.horizontal, 16)
    }

    /// Green behind the word whose popup is open, yellow behind the word being written.
    private func highlight(for word: Vocabulary, at index: Int) -> Color {
        if viewModel.selectedWord?.id == word.id { return .sage.opacity(0.5) }
        if viewModel.mode == .writing && index == viewModel.currentWordsIndex {
            return .appAccent.opacity(0.4)
        }
        return .clear
    }
}

/// One capsule per sentence, as wide as the sentence is long:
/// green = played, yellow = current, grey = still to come.
struct DialogueProgressBar: View {
    var viewModel: VideoViewModel

    private let spacing: CGFloat = 2

    var body: some View {
        GeometryReader { geo in
            let dialogues = viewModel.video.dialogues
            let total = dialogues.reduce(0) { $0 + $1.endTime - $1.startTime }
            let free = max(geo.size.width - spacing * CGFloat(max(dialogues.count - 1, 0)), 0)

            HStack(spacing: spacing) {
                ForEach(Array(dialogues.enumerated()), id: \.offset) { index, dialogue in
                    let share = total > 0 ? (dialogue.endTime - dialogue.startTime) / total : 0

                    Capsule()
                        .fill(color(at: index))
                        .frame(width: free * share)
                }
            }
        }
        .frame(height: 6)
    }

    private func color(at index: Int) -> Color {
        if index == viewModel.currentDialogueIndex { return .appAccent }
        return index < viewModel.currentDialogueIndex ? .segmentDone : .primary.opacity(0.1)
    }
}

#Preview {
    VideoPlayerView(viewModel: VideoViewModel(video: PreviewData.sampleVideo))
}
