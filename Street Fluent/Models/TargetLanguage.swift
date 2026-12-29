import Foundation

enum TargetLanguage: String, Identifiable, CaseIterable, Codable{
    
    var id: String {rawValue}  // uses rawValues "zh" for identity
    
    case chinese = "zh"
    case english = "en"
    case arabic = "ar"
    
    var flag: String {
        switch self {
        case .chinese: return "🇨🇳"
        case .english: return "🇬🇧"
        case .arabic:  return "🇸🇦"
        }
    }
    
    var displayName: String {
        switch self {
        case .chinese: return "Chinese"
        case .english: return "English"
        case .arabic:  return "Arabic"
        }
    }
    
    /// Pinyin / Latin spelling, worked out on the device. nil for English.
    func romanized(_ word: String) -> String? {
        self == .english ? nil : word.applyingTransform(.toLatin, reverse: false)
    }

    /// A word's level is saved as CEFR (A1...C2). This is how it's shown to a
    /// learner of this language. Chinese uses the same HSK bands as the videos.
    func levelLabel(forCEFR level: String) -> String {
        guard self == .chinese else { return level }
        switch level {
        case "A1":             return "HSK 1-2"
        case "A2":             return "HSK 3"
        case "B1":             return "HSK 4"
        case "B2", "C1", "C2": return "HSK 5-6"
        default:               return level
        }
    }

    var speechLocale: String {
        switch self {
        case .chinese: return "zh-CN"
        case .english: return "en-US"
        case .arabic:  return "ar-SA"
        }
    }
}
