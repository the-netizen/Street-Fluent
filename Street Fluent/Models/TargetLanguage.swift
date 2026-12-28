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

    var speechLocale: String {
        switch self {
        case .chinese: return "zh-CN"
        case .english: return "en-US"
        case .arabic:  return "ar-SA"
        }
    }
}
