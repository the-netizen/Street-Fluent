import SwiftUI
import SwiftData

/// Vocabulary tab with three modes: Review, Writing, All Words.
struct VocabularyView: View {
    @Query(sort: \BookmarkedWords.dateBookmarked, order: .reverse)
    private var allBookmarks: [BookmarkedWords]
    @Environment(\.modelContext) private var modelContext

    @State private var viewModel = VocabularyViewModel()
    private var settings = AppSettings.shared

    private var words: [BookmarkedWords] {
        allBookmarks.filter { $0.belongs(to: settings.selectedLanguage) }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Title
            HStack {
                Text(AppStrings.vocabTitle)
                    .font(.title.bold())
                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, 8)

            // Mode toggle
            ModeToggle(selected: $viewModel.selectedMode)
                .padding(.horizontal)
                .padding(.top, 12)

            // Content
            switch viewModel.selectedMode {
            case .review:
                ReviewModeView(viewModel: viewModel, words: words)
            case .writing:
                WritingModeView(viewModel: viewModel, words: words)
            case .allWords:
                AllWordsModeView(viewModel: viewModel, words: words)
                    .environment(\.modelContext, modelContext)
            }

            Spacer(minLength: 0)
        }
        .onChange(of: words.map(\.wordId), initial: true) {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                viewModel.sync(with: words)
            }
        }
    }
}

// MARK: - Mode toggle

/// Segmented pill toggle matching the Figma design: selected mode
/// gets a dark capsule, others are plain text on a light background.
struct ModeToggle: View {
    @Binding var selected: VocabularyViewModel.Mode

    var body: some View {
        HStack(spacing: 0) {
            ForEach(VocabularyViewModel.Mode.allCases, id: \.self) { mode in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { selected = mode }
                } label: {
                    Text(localizedLabel(for: mode))
                        .font(.subheadline.weight(selected == mode ? .semibold : .regular))
                        .foregroundStyle(selected == mode ? .white : .primary)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .background {
                            if selected == mode {
                                Capsule().fill(Color.slate)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Color(.systemGray6), in: Capsule())
    }

    private func localizedLabel(for mode: VocabularyViewModel.Mode) -> String {
        switch mode {
        case .review:   return AppStrings.vocabReview
        case .writing:  return AppStrings.vocabWriting
        case .allWords: return AppStrings.vocabAllWords
        }
    }
}

#Preview {
    VocabularyView()
        .modelContainer(for: [BookmarkedWords.self, WritingAttempt.self], inMemory: true)
}
