import SwiftUI
import SwiftData
import FirebaseCore

@main
struct StreetFluentApp: App {
    init() {
        FirebaseApp.configure() //set up firebase
    }
    
    var body: some Scene {
        WindowGroup {
            RootTabView() // tab bar is now the root (Home / Videos / Vocabulary)
        }
        .modelContainer(for: [
            BookmarkedWords.self,
            StudyRecord.self,
            VideoSession.self,
            VideoProgress.self,
            WritingAttempt.self,
            WordDetails.self
        ]) //creates DB on first launch to save these records.
        // this way, all chld views have access to DB
    }
}

