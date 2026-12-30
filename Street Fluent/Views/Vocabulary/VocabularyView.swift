import SwiftUI
import SwiftData

/// Vocabulary tab with three modes: Review, Writing, All Words.
struct VocabularyView: View {
    @Query(sort: \BookmarkedWords.dateBookmarked, order: .reverse)
    private var allBookmarks: [BookmarkedWords]

    @State private var viewModel = VocabularyViewModel()
    private var settings = AppSettings.shared

    /// Every saved word in this language (All words).
    private var words: [BookmarkedWords] {
        allBookmarks.filter { $0.belongs(to: settings.selectedLanguage) }
    }

    /// The ones to practise (Review and Writing).
    private var reviewWords: [BookmarkedWords] {
        viewModel.reviewWords(from: words)
    }

    var body: some View {
        VStack(spacing: 8) {
            // Mode toggle
            ModeToggle(selected: $viewModel.selectedMode)
                .padding(.horizontal)
                .padding(.top, 4)

            // Content
            switch viewModel.selectedMode {
            case .review:
                ReviewModeView(viewModel: viewModel, words: reviewWords)
            case .writing:
                WritingModeView(viewModel: viewModel, words: reviewWords)
            case .allWords:
                AllWordsModeView(viewModel: viewModel, words: words)
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Color.screenBackground)
        .onChange(of: reviewWords.map(\.wordId), initial: true) {
            withAnimation(.cardSlide) {
                viewModel.deck.sync(with: reviewWords)
            }
        }
    }
}

// MARK: - Study deck (Review and Writing)

/// Counter, card, then controls, packed toward the top so the card and buttons
/// sit comfortably under the thumb. Shows the empty state when there are no words.
struct StudyDeck<Card: View, Controls: View>: View {
    let deck: FlashcardViewModel
    let isEmpty: Bool
    @ViewBuilder var card: (CGSize) -> Card
    @ViewBuilder var controls: Controls

    @Environment(\.horizontalSizeClass) private var sizeClass

    var body: some View {
        if isEmpty {
            emptyState
        } else {
            VStack(spacing: 0) {
                Text("\(deck.currentIndex) / \(deck.roundSize)")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                // the biggest card that fits the free space
                GeometryReader { geo in
                    card(cardSize(in: geo.size))
                        .frame(width: geo.size.width, height: geo.size.height)
                }
                .padding(.horizontal)
                .frame(maxHeight: sizeClass == .regular ? 580 : 420)   // iPad : iPhone
                .padding(.top, 12)
                .layoutPriority(1)     // the card gets the space before the gap below

                controls
                    .padding(.top, 20)

                Spacer(minLength: 48)      // breathing room above the tab bar
            }
        }
    }

    private func cardSize(in space: CGSize) -> CGSize {
        let design = CGSize(width: 320, height: 420)   // size in Figma
        // the extra 48 leaves room for the cards peeking out on the sides
        let scale = min((space.width - 48) / design.width,
                        space.height / design.height,
                        1.4)                           // don't get huge on iPad
        return CGSize(width: max(0, design.width * scale),
                      height: max(0, design.height * scale))
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Text("0 / 0")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .padding(.top, 12)

            Spacer()

            Text(AppStrings.vocabNoWordsYet)
                .font(.title3.weight(.medium))
            Text(AppStrings.vocabNoWordsHint)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Spacer()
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
