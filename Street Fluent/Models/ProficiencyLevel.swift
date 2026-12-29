import Foundation

enum ProficiencyLevel: String, Identifiable, CaseIterable, Codable{
    
    var id: String {rawValue}
    
    case beginner = "beginner"
    case elementary = "elementary"
    case intermediate = "intermediate"
    case advanced = "advanced"
    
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
