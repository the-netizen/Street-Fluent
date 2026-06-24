import SwiftUI
import AVKit

struct VideoPlayerView: View {
    var viewModel: VideoViewModel
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        VStack(spacing: 0){
            
            // Video player
            if let player = viewModel.player { //if vid clicked and vidPlayer is created
                ZStack {
                    VideoPlayer(player: player) //from AVKit
                        .aspectRatio(16/9, contentMode: .fit)

                    if viewModel.isBuffering {
                        ProgressView()
                            .tint(.white)
                    }
                }
            } else {
                Rectangle()
                    .fill(Color.black.opacity(0.85))
                    .aspectRatio(16/9, contentMode: .fit)
                    .overlay {
                        // show a spinner while loading
                        ProgressView()
                            .tint(.white)
                    }
            }
            Rectangle().fill(.primary).frame(height: 3)
            
//            VStack{
                // Subtitle row
                HStack(spacing: 4) {
                    ForEach(Array(viewModel.currentWords.enumerated()), id: \.offset) { index, word in
                        Button{
                            //dictionary pop-up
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
                                    //highlight in writing mode
                                    //tapped word should become bold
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
                }//h
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 5)
                .padding(.top, 15)
                
                // Translation row
            ZStack(alignment: .center) {
                Text(viewModel.currentTranslation)
                    .font(.caption)
                    .foregroundStyle(.secondary)
//                    .lineLimit(nil)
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
                
        }//v
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(.systemBackground), lineWidth: 3)
        )
        .padding(.horizontal, 16) //box padding
    }
}

#Preview {
    VideoPlayerView(viewModel: VideoViewModel(video: PreviewData.sampleVideo))
}
