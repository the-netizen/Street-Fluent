import SwiftUI
import SwiftData

struct VideoStreaming: View {
    let video: Video
    @State private var viewModel: VideoViewModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @State private var screenWidth: CGFloat = 0

    /// The row minus the back button on the left and the same space on the right,
    /// so the toggle stays centred. Capped so it isn't stretched across an iPad.
    private var toggleWidth: CGFloat {
        min(max(screenWidth - 128, 220), 420)
    }
    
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
            .background(Color.screenBackground)
            
            //score card when video finished
            if viewModel.showScoreCard {
                ScoreCardOverlay(viewModel: viewModel, video: video)
            }
        }//z
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { screenWidth = $0 }
        .toolbar(.hidden, for: .tabBar)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarRole(.editor)   // back button shows just the chevron
        .toolbar {
            ToolbarItem(placement: .principal) {
                ModeToggle(modes: [.speaking, .writing],
                           selected: $viewModel.mode,
                           title: { $0 == .speaking ? AppStrings.speaking : AppStrings.vocabWriting },
                           icon: { $0 == .speaking ? "mic" : "pencil.line" },
                           unselectedColor: .secondary,
                           fillsWidth: true)
                    .frame(width: toggleWidth)
            }
        }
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
