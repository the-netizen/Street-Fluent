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
            Rectangle()
                .fill(Color(.systemBackground).opacity(0.8))
                .frame(height: 3)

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
        .frame(maxWidth: .infinity)
        .background(.road)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(.systemBackground), lineWidth: 3)
        )
        .padding(.horizontal, 16)
        .padding(.top, 20)
    }

    private var controlBar: some View {
        HStack {
            //back
            Button {
                viewModel.mode == .speaking
                    ? viewModel.goToPreviousDialogue()
                    : viewModel.goToPreviousWord()
            } label: {
                Image(systemName: "backward.fill")
            }

            Spacer()
            
            //pause
            Button { viewModel.togglePlayPause() } label: {
                Image(systemName: viewModel.isPlaying ? "pause.fill" : "play.fill")
            }

            Spacer()
            
            //forward
            Button {
                viewModel.mode == .speaking
                    ? viewModel.skipToNextDialogue()
                    : viewModel.skipToNextWord()
            } label: {
                Image(systemName: "forward.fill")
            }
        }
        .font(.title3)
        .foregroundStyle(Color(.systemBackground))
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
    }

    // ----- Speaking area

    private var speakingArea: some View {
        VStack {
            if viewModel.recordingState == .idle {
                micButton
            } else {
                recordingPlayback
            }

            // Dialogue counter always in the same corner regardless of state
//            VStack {
//                Spacer()
//                if viewModel.hasDialogues {
//                    Text(viewModel.dialogueProgress)
//                        .font(.caption2)
//                        .foregroundStyle(.tertiary)
//                        .padding(.bottom, 8)
//                }
//            }
        }
//        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var micButton: some View {
        Button {
            switch viewModel.recordingState {
            case .idle:      viewModel.startRecording()
            case .recording: viewModel.stopRecording()
            case .finished:  break
            }
        } label: {
            Image(systemName: recordingIcon)
                .font(.system(size: 80))
                .foregroundColor(.tangerine)
        }
        .disabled(!viewModel.isVideoPaused)
        .opacity(viewModel.isVideoPaused ? 1 : 0.3)
    }

    private var recordingIcon: String {
        switch viewModel.recordingState {
        case .idle:      return "mic.fill"
        case .recording: return "stop.circle.fill"
        case .finished:  return "mic.fill"
        }
    }

    private var recordingPlayback: some View {
        VStack(spacing: 8) {
            // Score
//            ZStack {
                if let score = viewModel.currentDialogueScore {
                    Text("\(score)%")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.tangerine)
                } else {
                    // Reserve height while score evaluate
                    Text(" ").font(.title2)
                }
            Spacer()

            // Waveform + playback button
            HStack {
                if viewModel.recordingState == .finished {
                    Button {
                        viewModel.isPlayingBack
                            ? viewModel.stopPlayback()
                            : viewModel.startPlayback()
                    } label: {
                        Image(systemName: viewModel.isPlayingBack
                              ? "pause.circle.fill"
                              : "play.circle.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(.tangerine)
                    }
                }

                Spacer()

                Waveform(
                    levels: viewModel.audioLevels,
                    isRecording: viewModel.recordingState == .recording,
                    playbackProgress: viewModel.playbackProgress,
                    onDrag: { progress in
                        if viewModel.recordingState == .finished {
                            viewModel.seekPlayback(to: progress)
                        }
                    },
                    onTap: {
                        if viewModel.recordingState == .recording {
                            viewModel.stopRecording()
                        } //stop rec on tap
                    }
                )
            }//h
            .frame(maxHeight: 200)
//            .frame(height: 100)
            .padding(.horizontal, 20)
            Spacer()
            
            Text(feedbackText)
                .font(.caption)
                .foregroundStyle(Color(.systemBackground))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            
            
        }
        //reset button
        .overlay(alignment: .topTrailing) {
            if viewModel.recordingState == .finished {
                Button { viewModel.resetRecording() } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.title3)
                        .foregroundStyle(Color(.systemBackground).opacity(0.75))
                        .padding(10)
                }
            }
        }
    }

    private var feedbackText: String {
        guard let score = viewModel.currentDialogueScore else { return " " }
        return AppStrings.pronunciationFeedback(score: score)
    }

    // ----- Writing area (PencilKit)

    private var writingArea: some View {
        ZStack {
            if viewModel.showTracingGuide, let word = viewModel.currentWord {
                GeometryReader { geo in
                    Text(word.word)
                        .font(.system(size: min(geo.size.width, geo.size.height) * 0.55))
                        .foregroundColor(Color.gray.opacity(0.5))
                        .allowsHitTesting(false)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }

            if let word = viewModel.currentWord {
                // the road colour is dark in light mode and light in dark mode
                WritingCanvas(wordId: word.id, canvasView: practiceCanvasView,
                              ink: colorScheme == .dark ? .black : .white,
                              isErasing: isErasing)
            }

            VStack {
                HStack(alignment: .top) {
                    Spacer()

                    Button { viewModel.showTracingGuide.toggle() } label: {
                        Image(systemName: viewModel.showTracingGuide ? "eye.slash" : "eye")
                            .foregroundStyle(Color(.systemBackground).opacity(0.75))
                    }

                    Button { practiceCanvasView.undoManager?.undo() } label: {
                        Image(systemName: "arrow.uturn.backward")
                            .foregroundStyle(Color(.systemBackground).opacity(0.75))
                    }

                    Button { practiceCanvasView.undoManager?.redo() } label: {
                        Image(systemName: "arrow.uturn.forward")
                            .foregroundStyle(Color(.systemBackground).opacity(0.75))
                    }

                    Button { isErasing.toggle() } label: {
                        Image(systemName: isErasing ? "eraser.fill" : "eraser")
                            .foregroundStyle(Color(.systemBackground).opacity(isErasing ? 1 : 0.75))
                    }
                }
                .font(.title3)
                .padding(.horizontal, 10)
                .padding(.top, 6)

                Spacer()

                // Done: keep this attempt and move to the next word
                HStack {
                    Spacer()
                    Button { saveAndContinue() } label: {
                        Image(systemName: "checkmark")
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.black)
                            .frame(width: 44, height: 44)
                            .background(Color.appAccent, in: Circle())
                    }
                    .padding(10)
                }
            }
        }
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
    .background(Color.bg)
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
    .background(Color.bg)
}
