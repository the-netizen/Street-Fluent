import SwiftUI
import AVKit
import SwiftData

struct VideoPlayerView: View {
    var viewModel: VideoViewModel
    @Environment(\.modelContext) private var modelContext
    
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

            // Non-interactive progress bar
            DialogueProgressBar(viewModel: viewModel)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)

            Rectangle().fill(.primary).frame(height: 1)
            
            // Subtitle row
            HStack(spacing: 4) {
                ForEach(Array(viewModel.currentWords.enumerated()), id: \.offset) { index, word in
                    Button {
                        if viewModel.selectedWord?.id == word.id {
                            viewModel.selectedWord = nil
                        } else {
                            viewModel.selectedWord = word
                        }
                    } label: {
                        Text(word.word)
                            .font(.title3)
                            .foregroundColor(.primary)
                            .background(
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(
                                        viewModel.mode == .writing && index == viewModel.currentWordsIndex
                                        ? Color.tangerine.opacity(0.4)
                                        : Color.clear
                                    )
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 5)
            .padding(.top, 10)
            
            // Translation row / dictionary popup
            ZStack(alignment: .center) {
                Text(viewModel.currentTranslation)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(10)
                
                if let word = viewModel.selectedWord {
                    DictionaryPopup(word: word) {
                        viewModel.selectedWord = nil
                    }
                    .id(word.id)
                    .environment(\.modelContext, modelContext)
                    .frame(height: 50)
                }
            }
            .frame(height: 60)
            .padding(.top, 4)
            .padding(.bottom, 9)
            .contentShape(Rectangle())
            .onTapGesture {
                viewModel.selectedWord = nil
            }
                
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(.systemBackground), lineWidth: 3)
        )
        .padding(.horizontal, 16)
    }
}

struct DialogueProgressBar: View {
    var viewModel: VideoViewModel

    var body: some View {
        GeometryReader { geo in
            let totalWidth = geo.size.width
            let duration = viewModel.videoDuration
            let current = viewModel.currentTime

            ZStack(alignment: .leading) {
                // Track background
                RoundedRectangle(cornerRadius: 3)
                    .fill(Color.primary.opacity(0.15))
                    .frame(height: 4)

                // Dialogue segment markers
                if duration > 0 {
                    ForEach(Array(viewModel.video.dialogues.enumerated()), id: \.offset) { index, dialogue in
                        let segStart = CGFloat(dialogue.startTime / duration) * totalWidth
                        let segWidth = CGFloat((dialogue.endTime - dialogue.startTime) / duration) * totalWidth
                        let isActive = index == viewModel.currentDialogueIndex

                        RoundedRectangle(cornerRadius: 2)
                            .fill(isActive ? Color.tangerine : Color.tangerine.opacity(0.3))
                            .frame(width: max(segWidth - 2, 2), height: isActive ? 6 : 4)
                            .offset(x: segStart + 1) // +1 for a 1pt gap between segments
                            .animation(.easeInOut(duration: 0.15), value: isActive)
                    }
                }

                // Playhead |
                if duration > 0 {
                    let playheadX = CGFloat(current / duration) * totalWidth
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Color.white)
                        .frame(width: 2, height: 10)
                        .offset(x: playheadX - 1)
                }
            }
            .frame(height: 10) // change hardcoding
        }
        .frame(height: 10)
    }
}

#Preview {
    VideoPlayerView(viewModel: VideoViewModel(video: PreviewData.sampleVideo))
}
