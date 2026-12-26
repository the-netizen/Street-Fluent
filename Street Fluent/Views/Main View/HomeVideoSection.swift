import SwiftUI

/// Title row plus a sideways list of video cards.
/// It shows one of four states: loading, error, empty, or the cards.
struct HomeVideoSection: View {
    let data: HomeVideoSectionData
    let isLoading: Bool
    let errorMessage: String?
    let onRetry: () -> Void
    let onSelect: (HomeVideoItem) -> Void

    var body: some View {
        VStack(spacing: 12) {
            SectionHeader(
                title: data.title,
                detail: data.items.count == 1 ? "1 video" : "\(data.items.count) videos"
            )

            if !data.items.isEmpty {
                cards
            } else if isLoading {
                ProgressView().frame(height: 220)
            } else if let errorMessage {
                VStack(spacing: 12) {
                    Text(errorMessage).foregroundStyle(.secondary)
                    Button("Retry", action: onRetry)
                }
                .font(.subheadline)
                .frame(height: 220)
            } else {
                Text(data.emptyMessage)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .frame(height: 120)
            }
        }
    }

    private var cards: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 15) {
                ForEach(data.items) { item in
                    Button {
                        onSelect(item)
                    } label: {
                        HomeVideoCard(item: item)
                    }
                    .buttonStyle(.plain)
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, 32, for: .scrollContent)
        .scrollTargetBehavior(.viewAligned) // snaps to a card
    }
}
