import Foundation


struct Video: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let thumbnailURL: String        // URL or local asset name
    let videoURL: String            // URL to video file (local or remote)
//    let duration: TimeInterval      // Total duration in seconds
    let language: TargetLanguage
    let level: ProficiencyLevel
//    let tags: [String]              // e.g., ["slang", "food", "travel"] not needed now
    let dialogues: [Dialogue]       // Ordered list of dialogue segments
    let isFeatured: Bool            // Show on home screen
    let dateAdded: Date
    var duration: TimeInterval = 0 // read from video file directly
    
    /// How many different words the video teaches.
    var wordCount: Int {
        Set(dialogues.flatMap { $0.words.map(\.id) }).count
    }
    
    var fullTranscript: String { // for vid description view
        dialogues.map { $0.originalText }.joined(separator: "\n")
    }
}

extension TimeInterval {
    /// 79 -> "1:19"
    var minutesAndSeconds: String {
        String(format: "%d:%02d", Int(self) / 60, Int(self) % 60)
    }
}
