import SwiftUI

struct PracticeArea: View {
    var viewModel: VideoViewModel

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
        switch score {
        case 80...100: return "Great work! Your pronunciation is strong. 🎉"
        case 60...79:  return "Good effort! Keep practising to improve your tones."
        case 40...59:  return "Your pronunciation could be better. Please try again."
        default:       return "Don't give up! Listening and repeating is how you improve."
        }
    }

    // ----- Writing area

    private var writingArea: some View {
        ZStack {
            // Tracing guide behind the canvas
            if viewModel.showTracingGuide, let word = viewModel.currentWord {
                GeometryReader { geo in
                    Text(word.word)
                        .font(.system(size: min(geo.size.width, geo.size.height) * 0.55))
                        .foregroundColor(Color.gray.opacity(0.5))
                        .allowsHitTesting(false)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }

            WritingCanvas(viewModel: viewModel)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Canvas controls
            VStack {
                HStack(alignment: .top) {
                    Spacer()

                    // Eye toggle
                    Button { viewModel.showTracingGuide.toggle() } label: {
                        Image(systemName: viewModel.showTracingGuide ? "eye.slash" : "eye")
                            .foregroundStyle(Color(.systemBackground).opacity(0.75))
                    }

                    // Undo last stroke
                    Button { viewModel.undoStroke() } label: {
                        Image(systemName: "arrow.uturn.backward")
                            .foregroundStyle(
                                viewModel.canUndo
                                    ? Color(.systemBackground).opacity(0.75)
                                    : Color(.systemBackground).opacity(0.25)
                            )
                    }
                    .disabled(!viewModel.canUndo)

                    // Redo
                    Button { viewModel.redoStroke() } label: {
                        Image(systemName: "arrow.uturn.forward")
                            .foregroundStyle(
                                viewModel.canRedo
                                    ? Color(.systemBackground).opacity(0.75)
                                    : Color(.systemBackground).opacity(0.25)
                            )
                    }
                    .disabled(!viewModel.canRedo)
                }
                .font(.title3)
                .padding(.horizontal, 10)
                .padding(.top, 6)

                Spacer()

                // Clear all strokes — bottom-trailing, matches speaking reset position
                HStack {
                    Spacer()
                    if viewModel.canUndo {
                        Button { viewModel.clearCanvas() } label: {
                            Image(systemName: "xmark.circle")
                                .font(.title3)
                                .foregroundStyle(Color(.systemBackground).opacity(0.75))
                                .padding(10)
                        }
                    }
                }
            }
        }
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
