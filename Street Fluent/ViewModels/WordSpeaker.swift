import AVFoundation

/// Speaks a word aloud using Apple's built-in text-to-speech.
/// Uses the language selected in AppSettings to pick the right voice.
@Observable
final class WordSpeaker {
    static let shared = WordSpeaker()

    private let synthesizer = AVSpeechSynthesizer()

    private init() {}

    func speak(_ text: String) {
        synthesizer.stopSpeaking(at: .immediate)

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(
            language: AppSettings.shared.selectedLanguage.speechLocale
        )
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.85

        synthesizer.speak(utterance)
    }
}
