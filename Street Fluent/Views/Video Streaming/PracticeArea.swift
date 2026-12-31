import SwiftUI
import SwiftData
import PencilKit

struct PracticeArea: View {
    var viewModel: VideoViewModel
    @Environment(\.modelContext) private var modelContext
    @State private var practiceCanvasView = PKCanvasView()
    @State private var isErasing = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 0) {
            controlBar
            Divider().overlay(Color.outline)

            // Fixed-height content zone — both modes occupy the same space
            // so the practice area never grows/shrinks when switching modes
            // or when recording state changes, preventing the video from
            // shifting up and down.
            Group {
                if viewModel.mode == .speaking {
                    speakingArea
                } else {
                    writingArea
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .clipShape(.rect(cornerRadius: 20))
        .cardSurface(border: .outline, lineWidth: 2)
        .padding(.horizontal, 16)
        .padding(.top, 15)
        .padding(.bottom, 8)
    }

    private var controlBar: some View {
        HStack {
            //back
            Button { viewModel.goBack() } label: {
                Image(systemName: "backward")
            }

            Spacer()

            //pause
            Button { viewModel.togglePlayPause() } label: {
                Image(systemName: viewModel.isPlaying ? "pause" : "play")
            }

            Spacer()

            //forward
            Button { viewModel.goForward() } label: {
                Image(systemName: "forward")
            }
        }
        .font(.title2)
        .foregroundStyle(.primary)
        .padding(.horizontal, 42)
        .frame(height: 48)
    }

    // ----- Speaking area: mic -> live waveform -> score

    @ViewBuilder private var speakingArea: some View {
        switch viewModel.recordingState {
        case .idle:      micButton
        case .recording: liveWaveform
        case .finished:  result
        }
    }

    private var micButton: some View {
        Button { viewModel.toggleRecording() } label: {
            Image(systemName: "mic")
                .font(.system(size: 56))
                .foregroundStyle(.black)
                .frame(width: 125, height: 125)
                .background(Color.appAccent, in: Circle())
                .shadow(color: .appAccent.opacity(0.7), radius: 6)   // soft glow
        }
        .buttonStyle(.plain)
        .disabled(!viewModel.isVideoPaused)
        .opacity(viewModel.isVideoPaused ? 1 : 0.3)
    }

    /// Tap the waveform to stop recording.
    private var liveWaveform: some View {
        Waveform(levels: viewModel.audioLevels,
                 isRecording: true,
                 playbackProgress: 0,
                 onTap: { viewModel.stopRecording() })
            .frame(height: 150)
            .padding(.horizontal, 8)
    }

    /// Score, playback, feedback, then Retry and Next.
    private var result: some View {
        VStack(spacing: 0) {
            // a space keeps the height while the score is being worked out
            Text(viewModel.currentDialogueScore.map { "\($0)%" } ?? " ")
                .font(.system(size: 50, weight: .bold))
                .foregroundStyle(Color.appAccent)

            Spacer()
            playbackRow
            Spacer()

            Text(feedbackText)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Spacer()

            HStack(spacing: 10) {
                actionButton(AppStrings.retry, icon: "arrow.counterclockwise",
                             fill: .slate.opacity(0.5), text: .primary) {
                    viewModel.resetRecording()
                }
                actionButton(AppStrings.next, icon: "arrow.forward", iconLast: true,
                             fill: .appAccent, text: .black) {
                    viewModel.skipToNextDialogue()
                }
            }
        }
        .padding(20)
    }

    private var playbackRow: some View {
        HStack(spacing: 18) {
            Button { viewModel.togglePlayback() } label: {
                Image(systemName: viewModel.isPlayingBack ? "pause" : "play")
                    .font(.title)
                    .foregroundStyle(.white)
                    .frame(width: 73, height: 73)
                    .background(Color.slate, in: Circle())
            }
            .buttonStyle(.plain)

            // drag across it to jump around in the recording
            Waveform(levels: viewModel.audioLevels,
                     isRecording: false,
                     playbackProgress: viewModel.playbackProgress,
                     onDrag: { viewModel.seekPlayback(to: $0) },
                     onTap: {})
                .frame(maxWidth: 200)
                .frame(height: 75)
        }
    }

    private func actionButton(_ title: String, icon: String, iconLast: Bool = false,
                              fill: Color, text: Color,
                              action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                if !iconLast { Image(systemName: icon) }
                Text(title)
                if iconLast { Image(systemName: icon) }
            }
            .font(.headline)
            .foregroundStyle(text)
            .frame(maxWidth: 140, minHeight: 47)
            .background(fill, in: .rect(cornerRadius: 20))
        }
        .buttonStyle(.plain)
    }

    private var feedbackText: String {
        guard let score = viewModel.currentDialogueScore else { return " " }
        return AppStrings.pronunciationFeedback(score: score)
    }

    // ----- Writing area (PencilKit)

    /// The canvas on top, the five tools in a row underneath.
    private var writingArea: some View {
        VStack(spacing: 0) {
            ZStack {
                tracingGuide
                if let word = viewModel.currentWord {
                    WritingCanvas(wordId: word.id, canvasView: practiceCanvasView,
                                  ink: colorScheme == .dark ? .white : .black,
                                  isErasing: isErasing)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            writingTools
        }
    }

    /// The current word, large and faint, to write over.
    @ViewBuilder private var tracingGuide: some View {
        if viewModel.showTracingGuide, let word = viewModel.currentWord {
            GeometryReader { geo in
                Text(word.word)
                    .font(.system(size: min(geo.size.width, geo.size.height) * 0.6, weight: .bold))
                    .foregroundStyle(Color.primary.opacity(0.1))
                    .lineLimit(1)
                    .minimumScaleFactor(0.2)   // long words shrink to fit
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .allowsHitTesting(false)           // touches go to the canvas
        }
    }

    private var writingTools: some View {
        HStack(spacing: 14) {
            ToolButton(icon: "eye", label: AppStrings.tracingGuide,
                       isOn: viewModel.showTracingGuide) {
                viewModel.showTracingGuide.toggle()
            }
            ToolButton(icon: "arrow.uturn.backward", label: AppStrings.undo) {
                practiceCanvasView.undoManager?.undo()
            }
            ToolButton(icon: "arrow.uturn.forward", label: AppStrings.redo) {
                practiceCanvasView.undoManager?.redo()
            }
            // highlighted = erasing, tap again to go back to the pen
            ToolButton(icon: "eraser", label: AppStrings.eraser, isOn: isErasing) {
                isErasing.toggle()
            }
            // Done: keep this attempt and move to the next word
            ToolButton(icon: "checkmark", label: AppStrings.done,
                       fill: .appAccent, iconColor: .black, action: saveAndContinue)
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 20)
    }

    private func saveAndContinue() {
        guard let word = viewModel.currentWord else { return }
        WritingStore.save(practiceCanvasView.drawing, wordId: word.id,
                          canvasSize: practiceCanvasView.bounds.size, in: modelContext)
        isErasing = false
        viewModel.skipToNextWord()
    }
}

#Preview {
    VStack {
        Spacer()
        PracticeArea(viewModel: VideoViewModel(video: PreviewData.sampleVideo))
    }
    .background(Color.screenBackground)
}

#Preview("After recording") {
    let vm = VideoViewModel(video: PreviewData.sampleVideo)
    vm.currentDialogueScore = 100
    vm.recordingState = .finished
    vm.audioLevels = [0.3, 0.6, 0.8, 0.4, 0.9, 0.2, 0.7, 0.5, 0.8, 0.3]
    return VStack {
        Spacer()
        PracticeArea(viewModel: vm)
    }
    .background(Color.screenBackground)
}
