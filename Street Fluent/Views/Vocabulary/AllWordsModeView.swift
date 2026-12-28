import SwiftUI
import SwiftData

/// All Words mode: search bar, mastery stat cards, scrollable word list.
/// Tapping a word opens a detail popup (VocabFlashCard).
struct AllWordsModeView: View {
    @Bindable var viewModel: VocabularyViewModel
    let words: [BookmarkedWords]
    @Environment(\.modelContext) private var modelContext

    @State private var showNewWordSheet = false

    private var filtered: [BookmarkedWords] {
        viewModel.filteredWords(from: words)
    }

    var body: some View {
        VStack(spacing: 12) {
            // Search bar
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField(AppStrings.vocabSearch, text: $viewModel.searchText)
                    .textFieldStyle(.plain)

                if !viewModel.searchText.isEmpty {
                    Button { viewModel.searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(10)
            .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal)
            .padding(.top, 12)

            ScrollView {
                VStack(spacing: 16) {
                    // Mastery stat cards
                    masteryStats
                        .padding(.horizontal)

                    // Word list
                    if filtered.isEmpty {
                        emptyResults
                    } else {
                        LazyVStack(spacing: 0) {
                            ForEach(filtered) { word in
                                WordRow(word: word)
                                    .onTapGesture {
                                        viewModel.selectedWord = word
                                    }

                                if word.id != filtered.last?.id {
                                    Divider().padding(.leading, 100)
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Add new word button
                    Button {
                        showNewWordSheet = true
                    } label: {
                        Text(AppStrings.vocabAddNewWord)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background {
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                                    .foregroundStyle(.secondary.opacity(0.4))
                            }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
            }
        }
        .readableWidth()
        // Word detail popup
        .overlay {
            if let word = viewModel.selectedWord {
                wordDetailOverlay(word)
            }
        }
        .sheet(isPresented: $showNewWordSheet) {
            NewWordSheet()
        }
    }

    // MARK: - Mastery stat cards

    private var masteryStats: some View {
        HStack(spacing: 12) {
            MasteryStatCard(
                count: viewModel.masteryCount(.new, in: words),
                label: AppStrings.vocabLearning,
                color: Color.profLearning
            )
            MasteryStatCard(
                count: viewModel.masteryCount(.learning, in: words),
                label: AppStrings.vocabFamiliar,
                color: Color.profFamiliar
            )
            MasteryStatCard(
                count: viewModel.masteryCount(.known, in: words),
                label: AppStrings.vocabMastered,
                color: Color.profMastered
            )
        }
    }

    // MARK: - Empty results

    private var emptyResults: some View {
        VStack(spacing: 8) {
            if viewModel.searchText.isEmpty {
                Text(AppStrings.vocabNoWordsYet)
                    .font(.title3.weight(.medium))
                Text(AppStrings.vocabNoWordsHint)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            } else {
                Text(AppStrings.vocabNoResults)
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.top, 40)
    }

    // MARK: - Word detail overlay

    private func wordDetailOverlay(_ word: BookmarkedWords) -> some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture { viewModel.selectedWord = nil }

            VStack(spacing: 16) {
                VocabFlashCard(word: word, isFlipped: true)
                    .frame(width: 320, height: 400)

                Button {
                    viewModel.selectedWord = nil
                    viewModel.selectedMode = .writing
                } label: {
                    Text(AppStrings.vocabPractice)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 12)
                        .background(Color.appAccent, in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .transition(.opacity)
        .animation(.easeOut(duration: 0.2), value: viewModel.selectedWord?.id)
    }
}

// MARK: - Mastery stat card

struct MasteryStatCard: View {
    let count: Int
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text("\(count)")
                .font(.title2.bold())
            Text(label)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(color.opacity(0.35), in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12)
            .stroke(color, lineWidth: 1.5))
    }
}

// MARK: - Word row

struct WordRow: View {
    let word: BookmarkedWords

    var body: some View {
        HStack(spacing: 12) {
            // Word + pronunciation
            VStack(alignment: .leading, spacing: 2) {
                Text(word.word)
                    .font(.title2)
                if !word.pronunciation.isEmpty {
                    Text(word.pronunciation)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 70, alignment: .leading)

            // Definition + part of speech + mastery bar
            VStack(alignment: .leading, spacing: 4) {
                Text(word.definitions.first ?? "")
                    .font(.subheadline)
                    .lineLimit(1)

                if !word.partOfSpeech.isEmpty {
                    Text(word.partOfSpeech)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                MasteryBar(level: word.masteryLevel)
            }

            Spacer()

            // Difficulty badge + bookmark
            VStack(alignment: .trailing, spacing: 8) {
                Image(systemName: word.isBookmarked ? "bookmark.fill" : "bookmark")
                    .foregroundStyle(.primary)

                if !word.difficultyLevel.isEmpty {
                    Text(word.difficultyLevel)
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(difficultyColor(word.difficultyLevel),
                                    in: RoundedRectangle(cornerRadius: 4))
                }
            }
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }

    private func difficultyColor(_ level: String) -> Color {
        switch level {
        case "A1": return .green
        case "A2": return .sage
        case "B1": return .orange
        case "B2": return .red
        case "C1", "C2": return .purple
        default:   return .gray
        }
    }
}

// MARK: - Mastery progress bar

struct MasteryBar: View {
    let level: BookmarkedWords.MasteryLevel

    private var progress: CGFloat {
        switch level {
        case .new:      return 0.15
        case .learning: return 0.55
        case .known:    return 1.0
        }
    }

    private var barColor: Color {
        switch level {
        case .new:      return .profLearning
        case .learning: return .profFamiliar
        case .known:    return .profMastered
        }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color(.systemGray5))
                Capsule()
                    .fill(barColor)
                    .frame(width: geo.size.width * progress)
            }
        }
        .frame(height: 6)
    }
}

// MARK: - New word sheet

/// Empty flashcard form for adding slang/dialect words manually.
struct NewWordSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var word = ""
    @State private var pronunciation = ""
    @State private var definition = ""
    @State private var partOfSpeech = ""

    private var settings = AppSettings.shared

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(AppStrings.newWordWordPlaceholder, text: $word)
                    TextField(AppStrings.newWordPronunciationPlaceholder, text: $pronunciation)
                    TextField(AppStrings.newWordDefinitionPlaceholder, text: $definition)
                    TextField(AppStrings.newWordPartOfSpeechPlaceholder, text: $partOfSpeech)
                }
            }
            .navigationTitle(AppStrings.newWordTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppStrings.newWordCancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(AppStrings.newWordSave) { saveWord() }
                        .disabled(word.isEmpty || definition.isEmpty)
                        .fontWeight(.semibold)
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func saveWord() {
        let langPrefix = settings.selectedLanguage.rawValue
        let wordId = "\(langPrefix)_custom_\(word.lowercased().replacingOccurrences(of: " ", with: "_"))_\(Int(Date().timeIntervalSince1970))"

        let bookmark = BookmarkedWords(
            wordId: wordId,
            word: word,
            pronunciation: pronunciation,
            definitions: [definition],
            partOfSpeech: partOfSpeech,
            isCustom: true,
            isBookmarked: true
        )
        modelContext.insert(bookmark)
        dismiss()
    }
}
