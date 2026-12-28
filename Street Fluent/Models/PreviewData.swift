import Foundation

// offline data for #Preview {}

enum PreviewData {
    static let sampleVideo = Video(
        id: "zh_001",
        title: "新年快乐",
        description: "Message to a friend for new years.",
        thumbnailURL: "",
        videoURL: "",
        language: .chinese,
        level: .beginner,
        dialogues: SubtitleLoader.loadDialogues(for: "zh_001", language: .chinese),
        isFeatured: true,
        dateAdded: Date()
    )
}
