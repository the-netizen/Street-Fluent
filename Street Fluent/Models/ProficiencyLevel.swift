import Foundation

enum ProficiencyLevel: String, Identifiable, CaseIterable, Codable{
    
    var id: String {rawValue}
    
    case beginner = "beginner"
    case elementary = "elementary"
    case intermediate = "intermediate"
    case advanced = "advanced"
    
    var displayName: String {
        switch self {
        case .beginner:     return "Beginner"
        case .elementary:   return "Elementary"
        case .intermediate: return "Intermediate"
        case .advanced:     return "Advanced"
        }
    }
    
    var chineseDisplayName: String {
        switch self {
        case .beginner:     return "HSK 1-2"
        case .elementary:   return "HSK 3"
        case .intermediate: return "HSK 4"
        case .advanced:     return "HSK 5-6"
        }
    }

    var cefrLabel: String {
        switch self {
        case .beginner:     return "A1"
        case .elementary:   return "A2"
        case .intermediate: return "B1"
        case .advanced:     return "B2"
        }
    }
}

enum LearningMode: String{ //enum allows state toggle, better than collection
    case speaking
    case writing
}

enum RecordingState {
    case idle
    case recording
    case finished
}
