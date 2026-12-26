import SwiftUI
import SwiftData

/// Vocabulary tab.
/// Temporary: shows the existing flashcards so the tab isn't empty.
/// Steps 8–11 replace this with the Review / Writing / All words layout.
struct VocabularyView: View {
    var body: some View {
        ScrollView {
            FlashcardView()
                .padding(.top, 8)
        }
        .navigationTitle(AppStrings.tabVocabulary)
    }
}

#Preview {
    NavigationStack { VocabularyView() }
        .modelContainer(for: BookmarkedWords.self, inMemory: true)
}
