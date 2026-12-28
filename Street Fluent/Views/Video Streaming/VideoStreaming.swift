import SwiftUI
import SwiftData

struct VideoStreaming: View {
    let video: Video
    @State private var viewModel: VideoViewModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    
    /// `startIndex` is the dialogue to resume from (0 = the beginning)
    init(video: Video, startIndex: Int = 0) {
        self.video = video
        self._viewModel = State(initialValue: VideoViewModel(video: video, startIndex: startIndex))
    }
    
    var body: some View {
        ZStack{
            // Wide screen (iPad or landscape): video and practice side by side.
            // AnyLayout switches without recreating the views, so nothing resets.
            GeometryReader { geo in
                let layout = geo.size.width > geo.size.height
                    ? AnyLayout(HStackLayout(alignment: .top, spacing: 0))
                    : AnyLayout(VStackLayout(spacing: 0))
                layout {
                    VideoPlayerView(viewModel: viewModel)
                    PracticeArea(viewModel: viewModel)
                }
            }
            .background(Color.bg)
            
            //score card when video finished
            if viewModel.showScoreCard {
                ScoreCardOverlay(viewModel: viewModel, video: video)
            }
        }//z
//        .contentShape(Rectangle())
//            .simultaneousGesture(
//                TapGesture().onEnded {
//                    viewModel.selectedWord = nil
//                }
//            ) //dismiss dictionary popup when tapped anywhere
        .toolbar(.hidden, for: .tabBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                // tap to switch between speaking nd writing
                Button {
                    viewModel.mode = (viewModel.mode == .speaking) ? .writing : .speaking
                } label: {
                    // icon changes based on current mode
                    Image(systemName: viewModel.mode == .speaking ? "pencil" : "mic.fill")
                }
            }
        }//toolbar
        .onAppear { viewModel.setupPlayer() }
        .onDisappear {
            viewModel.saveProgress(in: modelContext) // so Home can offer "Resume"
            viewModel.cleanup()                      // stop the player and its observers
        }
        // Also save when the app goes to the background, in case it gets closed there
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { viewModel.saveProgress(in: modelContext) }
        }
    }
}
#Preview {
    VideoStreaming(video: PreviewData.sampleVideo)
}
