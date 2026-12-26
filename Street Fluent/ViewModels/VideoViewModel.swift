import Foundation
import SwiftData
import AVFoundation

@Observable
class VideoViewModel {
    let video: Video
    var player: AVPlayer?
    var isBuffering = false
    var isVideoPaused = false      // auto-paused at a dialogue boundary
    var isUserPaused = false       // user manually tapped pause
    var isPlaying = false
    var currentDialogueIndex = 0
    private var isSeekingManually = false

    // Progress bar
    var currentTime: TimeInterval = 0
    var videoDuration: TimeInterval = 0

    var mode: LearningMode = .speaking
    var recordingState: RecordingState = .idle

    var audioLevels: [CGFloat] = []
    var playbackProgress: CGFloat = 0
    var isPlayingBack = false

    var currentDialogueScore: Int? = nil
    var perDialogueScores: [Int: Int] = [:]
    var showScoreCard = false
    var sessionComplete = false

    var currentSubtitle = ""
    var currentTranslation = ""
    var currentWords: [Vocabulary] = []
    var currentWordsIndex: Int = 0

    var selectedWord: Vocabulary? = nil

    var strokes: [[CGPoint]] = []
    var redoStack: [[CGPoint]] = []   // strokes removed by undo, available for redo
    var currentStroke: [CGPoint] = []
    var showTracingGuide: Bool = false

    private var boundaryObserver: Any?
    private var periodicObserver: Any?
    private var statusObserver: NSKeyValueObservation?
    private var durationObserver: NSKeyValueObservation?
    private var audioRecorder: AVAudioRecorder?
    private var audioLevelsTimer: Timer?
    private var audioRecordingURL: URL {
        FileManager.default.temporaryDirectory.appendingPathComponent("recording.m4a")
    }
    private var audioPlayer: AVAudioPlayer?
    private var playbackTimer: Timer?

    var currentWord: Vocabulary? {
        guard let dialogue = currentDialogue,
              dialogue.words.indices.contains(currentWordsIndex) else { return nil }
        return dialogue.words[currentWordsIndex]
    }

    var currentDialogue: Dialogue? {
        guard video.dialogues.indices.contains(currentDialogueIndex) else { return nil }
        return video.dialogues[currentDialogueIndex]
    }

    var isLastDialogue: Bool {
        currentDialogueIndex >= video.dialogues.count - 1
    }

    var hasDialogues: Bool {
        !video.dialogues.isEmpty
    }

    var dialogueProgress: String {
        "\(currentDialogueIndex + 1) / \(video.dialogues.count)"
    }

    var overallScore: Int {
        guard !perDialogueScores.isEmpty else { return 0 }
        return perDialogueScores.values.reduce(0, +) / perDialogueScores.count
    }

    // True when there are strokes on the canvas that can be undone
    var canUndo: Bool { !strokes.isEmpty }
    // True when there are strokes in the redo stack
    var canRedo: Bool { !redoStack.isEmpty }

    private let startIndex: Int   // dialogue to resume from

    init(video: Video, startIndex: Int = 0) {
        self.video = video
        // Fall back to the start if the saved position no longer exists
        self.startIndex = video.dialogues.indices.contains(startIndex) ? startIndex : 0
        self.currentDialogueIndex = self.startIndex
    }

    func setupPlayer() {
        guard !video.videoURL.isEmpty else { return }
        guard let url = URL(string: video.videoURL) else { return }

        let item = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: item)
        isBuffering = true

        statusObserver = item.observe(\.status, options: [.new]) { [weak self] item, _ in
            DispatchQueue.main.async {
                let wasBuffering = self?.isBuffering ?? false
                self?.isBuffering = (item.status != .readyToPlay)
                if wasBuffering, item.status == .readyToPlay {
                    self?.startFromSavedPosition()
                }
            }
        }

        durationObserver = item.observe(\.duration, options: [.new]) { [weak self] item, _ in
            DispatchQueue.main.async {
                let d = item.duration.seconds
                if d.isFinite && d > 0 { self?.videoDuration = d }
            }
        }

        // While we wait to jump to the saved dialogue, ignore the player's
        // "time is 0:00" updates, or they would reset us to dialogue 0.
        isSeekingManually = startIndex > 0

        setupBoundaryObserver()
        setupPeriodicObserver()

        // BUG FIX (#2): The video file ends a few seconds after the last
        // dialogue's endTime. Previously, AVPlayerItemDidPlayToEndTime fired
        // and immediately showed the score card, skipping the user's chance
        // to practise the final dialogue.
        //
        // Fix: only show the score card from "end of file" if the user is
        // NOT currently paused at the last boundary (isVideoPaused == false).
        // If they ARE sitting at that boundary pause, skipToNextDialogue()
        // will show the score card after they've had their practice attempt.
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: player?.currentItem,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            if !self.isVideoPaused {
                self.finishVideo()
            }
        }

        updateSubtitles()
    }

    // Pauses at each dialogue's endTime.
    // Guards: must be actual playback (rate > 0) not a buffering-internal seek,
    // and not mid-seek from our own navigation.
    private func setupBoundaryObserver() {
        guard let player, hasDialogues else { return }

        let boundaries = video.dialogues.map { dialogue in
            NSValue(time: CMTime(seconds: dialogue.endTime, preferredTimescale: 600))
        }

        boundaryObserver = player.addBoundaryTimeObserver(
            forTimes: boundaries,
            queue: .main
        ) { [weak self] in
            guard let self else { return }
            guard !self.isSeekingManually else { return }
            guard let p = self.player, p.rate > 0 else { return }

            self.pause()
            self.isVideoPaused = true
            self.resetRecording()
        }
    }

    private func setupPeriodicObserver() {
        guard let player else { return }
        periodicObserver = player.addPeriodicTimeObserver(
            forInterval: CMTime(seconds: 0.2, preferredTimescale: 600),
            queue: .main
        ) { [weak self] time in
            guard let self else { return }
            self.currentTime = time.seconds
            self.updateDialogueForTime(time.seconds)
        }
    }

    private func startFromSavedPosition() {
        if startIndex > 0 {
            navigateToDialogue(at: startIndex) // seeks there, then plays
        } else {
            play()
        }
    }

    func play() {
        player?.play()
        isPlaying = true
        isUserPaused = false
    }

    func pause() {
        player?.pause()
        isPlaying = false
    }

    func togglePlayPause() {
        if isPlaying {
            pause()
            isUserPaused = true
        } else {
            play()
            isUserPaused = false
        }
    }

    // ----- Dialogue navigation

    func skipToNextDialogue() {
        guard !isLastDialogue else {
            resetRecording()
            pause()
            finishVideo()
            return
        }
        navigateToDialogue(at: currentDialogueIndex + 1)
    }

    private func finishVideo() {
        sessionComplete = true   // stays true after the score card closes
        showScoreCard = true
    }

    func replayCurrentDialogue() {
        navigateToDialogue(at: currentDialogueIndex)
    }

    func goToPreviousDialogue() {
        navigateToDialogue(at: max(0, currentDialogueIndex - 1))
    }

    private func navigateToDialogue(at index: Int) {
        guard video.dialogues.indices.contains(index) else { return }

        resetRecording()
        isVideoPaused = false
        isUserPaused = false
        isSeekingManually = true

        currentDialogueIndex = index
        updateSubtitles()

        let target = video.dialogues[index]
        let seekTime = CMTime(seconds: target.startTime + 0.05, preferredTimescale: 600)

        player?.seek(to: seekTime, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] finished in
            guard let self, finished else { return }
            self.isSeekingManually = false
            self.play()
        }
    }

    private func updateDialogueForTime(_ seconds: TimeInterval) {
        if isSeekingManually { return }
        if isVideoPaused {
            let atBoundary = video.dialogues.contains { abs(seconds - $0.endTime) < 0.3 }
            if atBoundary { return }
        }
        for (index, dialogue) in video.dialogues.enumerated() {
            if seconds >= dialogue.startTime && seconds < dialogue.endTime {
                if currentDialogueIndex != index {
                    currentDialogueIndex = index
                    updateSubtitles()
                }
                return
            }
        }
    }

    private func updateSubtitles() {
        currentWordsIndex = 0
        clearCanvas()
        selectedWord = nil
        guard let dialogue = currentDialogue else {
            currentSubtitle = ""
            currentTranslation = ""
            currentWords = []
            return
        }
        currentSubtitle = dialogue.originalText
        currentTranslation = dialogue.translatedText
        currentWords = dialogue.words
    }

    func cleanup() {
        if let boundaryObserver { player?.removeTimeObserver(boundaryObserver) }
        if let periodicObserver { player?.removeTimeObserver(periodicObserver) }
        statusObserver?.invalidate(); statusObserver = nil
        durationObserver?.invalidate(); durationObserver = nil
        NotificationCenter.default.removeObserver(self)
        player?.pause()
        player = nil
    }

    // ----- Audio recording

    func startRecording() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default)
            try session.setActive(true)
        } catch { return }

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1
        ]
        do {
            audioRecorder = try AVAudioRecorder(url: audioRecordingURL, settings: settings)
            audioRecorder?.isMeteringEnabled = true
            audioRecorder?.record()
            recordingState = .recording
            audioLevels = []
            audioLevelsTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
                guard let self, let r = self.audioRecorder, r.isRecording else { return }
                r.updateMeters()
                let normalized = CGFloat(max(0, (r.averagePower(forChannel: 0) + 50) / 50))
                self.audioLevels.append(normalized)
            }
        } catch { return }
    }

    func stopRecording() {
        audioLevelsTimer?.invalidate(); audioLevelsTimer = nil
        audioRecorder?.stop(); audioRecorder = nil
        recordingState = .finished
        guard let expectedText = currentDialogue?.originalText else { return }
        SpeechEvaluator.evaluate(
            recordingURL: audioRecordingURL,
            expected: expectedText,
            locale: video.language.speechLocale
        ) { [weak self] score in
            guard let self else { return }
            self.currentDialogueScore = score
            if let score { self.perDialogueScores[self.currentDialogueIndex] = score }
        }
    }

    func resetRecording() {
        playbackTimer?.invalidate(); playbackTimer = nil
        audioPlayer?.stop(); audioPlayer = nil
        audioLevelsTimer?.invalidate(); audioLevelsTimer = nil
        audioRecorder?.stop(); audioRecorder = nil
        recordingState = .idle
        audioLevels = []
        playbackProgress = 0
        isPlayingBack = false
        currentDialogueScore = nil
    }

    func startPlayback() {
        if let p = audioPlayer {
            p.play(); isPlayingBack = true; startPlaybackTimer(); return
        }
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: audioRecordingURL)
            audioPlayer?.prepareToPlay()
            if playbackProgress > 0, let p = audioPlayer {
                p.currentTime = Double(playbackProgress) * p.duration
            }
            audioPlayer?.play(); isPlayingBack = true; startPlaybackTimer()
        } catch { return }
    }

    func stopPlayback() {
        audioPlayer?.pause(); isPlayingBack = false
        playbackTimer?.invalidate(); playbackTimer = nil
    }

    func seekPlayback(to progress: CGFloat) {
        playbackProgress = progress
        if let p = audioPlayer { p.currentTime = Double(progress) * p.duration }
    }

    private func startPlaybackTimer() {
        playbackTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            guard let self, let p = self.audioPlayer else { return }
            if p.isPlaying {
                self.playbackProgress = CGFloat(p.currentTime / p.duration)
            } else {
                self.isPlayingBack = false
                self.playbackProgress = 0
                self.playbackTimer?.invalidate(); self.playbackTimer = nil
            }
        }
    }

    func restartVideo() {
        resetRecording()
        perDialogueScores = [:]
        sessionComplete = false
        currentDialogueIndex = 0
        updateSubtitles()
        isSeekingManually = true
        player?.seek(to: .zero) { [weak self] finished in
            guard let self, finished else { return }
            self.isSeekingManually = false
            self.play()
        }
    }

    // ----- Writing mode canvas

    func addPointToStroke(_ point: CGPoint) {
        currentStroke.append(point)
    }

    func finishStroke() {
        guard !currentStroke.isEmpty else { return }
        strokes.append(currentStroke)
        currentStroke = []
        // A new stroke clears the redo stack — you can't redo after drawing
        redoStack = []
    }

    // Remove the most recent stroke and put it in the redo stack
    func undoStroke() {
        guard !strokes.isEmpty else { return }
        redoStack.append(strokes.removeLast())
    }

    // Restore the most recently undone stroke
    func redoStroke() {
        guard !redoStack.isEmpty else { return }
        strokes.append(redoStack.removeLast())
    }

    func clearCanvas() {
        strokes = []
        currentStroke = []
        redoStack = []
    }

    func skipToNextWord() {
        guard let dialogue = currentDialogue else { return }
        if currentWordsIndex < dialogue.words.count - 1 {
            currentWordsIndex += 1
            clearCanvas()
        } else {
            currentWordsIndex = 0
            skipToNextDialogue()
        }
    }

    func goToPreviousWord() {
        if currentWordsIndex > 0 {
            currentWordsIndex -= 1
            clearCanvas()
        } else {
            goToPreviousDialogue()
        }
    }

    /// Remembers where the user stopped. Creates the record the first time,
    /// and updates the same record after that.
    func saveProgress(in modelContext: ModelContext) {
        // Opening a video and leaving right away doesn't count as watching it
        guard currentDialogueIndex > 0 || sessionComplete || !perDialogueScores.isEmpty else { return }

        let id = video.id
        let descriptor = FetchDescriptor<VideoProgress>(predicate: #Predicate { $0.videoID == id })
        let progress: VideoProgress
        if let existing = try? modelContext.fetch(descriptor).first {
            progress = existing
        } else {
            progress = VideoProgress(videoID: id)
            modelContext.insert(progress)
        }
        progress.update(
            dialogueIndex: currentDialogueIndex,
            dialogueCount: video.dialogues.count,
            isFinished: sessionComplete
        )
        do {
            try modelContext.save()
        } catch {
            print("❌ Progress save failed: \(error)")
        }
    }

    func saveSession(in modelContext: ModelContext) {
        let session = VideoSession(
            videoID: video.id,
            videoTitle: video.title,
            dialoguesAttempted: perDialogueScores.count,
            dialoguesTotal: video.dialogues.count,
            avgScore: overallScore
        )
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let endOfDay = Calendar.current.date(byAdding: .day, value: 1, to: startOfDay)!
        let descriptor = FetchDescriptor<StudyRecord>(
            predicate: #Predicate { $0.date >= startOfDay && $0.date < endOfDay }
        )
        let studyRecord: StudyRecord
        if let existing = try? modelContext.fetch(descriptor).first {
            studyRecord = existing
        } else {
            studyRecord = StudyRecord(date: startOfDay)
            modelContext.insert(studyRecord)
        }
        studyRecord.sessions.append(session)
        modelContext.insert(session)
        do {
            try modelContext.save()
            print("✅ Session saved. Total sessions: \(studyRecord.sessions.count)")
        } catch {
            print("❌ Save failed: \(error)")
        }
    }
}
