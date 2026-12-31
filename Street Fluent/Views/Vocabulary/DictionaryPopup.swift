import SwiftUI
import SwiftData

struct DictionaryPopup: View {
    let word: Vocabulary
    
    // to save word to disk, we need model context
    @Environment(\.modelContext) private var modelContext
        
    // check if already bookmarked to toggle icon
    @Query private var allBookmarks: [BookmarkedWords]
    private var isBookmarked: Bool {
        allBookmarks.contains { $0.wordId == word.id && $0.isBookmarked }
    }
    
    // looked up and saved the first time a word is opened
    @State private var details: WordDetails?
    @State private var isLoading = false

    private var definitions: [String] {
        word.definitions.isEmpty ? details?.definitions ?? [] : word.definitions
    }

    var body: some View {
        HStack(spacing: 0){
            // char
            VStack{
                Text(word.word)
                    .font(.title3)
                    .foregroundStyle(.primary)
                Text(word.pinyin ?? "")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
//            .frame(maxWidth: .infinity)
            .frame(width: 80)
//            .padding(.vertical, 8)
            
            Rectangle()
               .fill(Color.primary.opacity(0.15))
               .frame(width: 1)
               .padding(.vertical, 8)
            
            // dictionary scroll
            ScrollView{
                VStack(alignment: .leading, spacing: 2){
                    if isLoading && definitions.isEmpty {
                        ProgressView()
                    } else if definitions.isEmpty {
                        Text(AppStrings.noDefinition)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    ForEach(definitions, id: \.self) {definition in
                        Text(definition)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
            }
            .frame(maxHeight: 70) //will scroll outside this
            
            Rectangle()
               .fill(Color.primary.opacity(0.15))
               .frame(width: 1)
               .padding(.vertical, 8)
            
            // bookmark
            Button {
                toggleBookmark()
            } label: {
                Image(systemName: isBookmarked ? "bookmark.fill" : "bookmark")
                    .font(.title2)
                    .foregroundColor(.primary)
            }
            .frame(width: 50)
            .disabled(definitions.isEmpty && isLoading)   // wait for a definition

        }//h
        // solid card underneath, so the translation behind doesn't show through
        .background(Color.sage.opacity(0.6))
        .clipShape(.rect(cornerRadius: 20))
        .cardSurface(border: .outline, lineWidth: 2)
        .padding(.horizontal, 16)
        .frame(maxWidth: 370)
        .task(id: word.id) { await loadDetails() }
    }

    private func loadDetails() async {
        isLoading = true
        details = await WordEnricher.details(wordId: word.id, word: word.word,
                                             knownDefinitions: word.definitions, in: modelContext)
        isLoading = false
        // bookmarked before the details arrived: complete the saved word too
        if let details, let saved = allBookmarks.first(where: { $0.wordId == word.id }) {
            WordEnricher.fill(saved, from: details)
        }
    }
    private func toggleBookmark() {
        BookmarkStore.toggle(word, saved: allBookmarks.first { $0.wordId == word.id },
                             details: details, in: modelContext)
    }
}

#Preview {
    DictionaryPopup(
        word: Vocabulary(
        id: "zh_sheng1",
        word: "生",
        pinyin: "shēng",
        definitions: ["to grow", "to live", "to arise"],
        level: .beginner
        )
    )
}
