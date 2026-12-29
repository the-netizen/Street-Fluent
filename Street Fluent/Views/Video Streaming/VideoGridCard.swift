import SwiftUI

/// One card in the Videos grid: thumbnail with level, progress and duration,
/// then title and sentence/word count.
struct VideoGridCard: View {
    let item: HomeVideoItem

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            thumbnail

            Text(item.video.title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)

            Text(item.detailText)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.cardFront, in: .rect(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12)
            .stroke(Color.primary.opacity(0.85), lineWidth: 1))
        .contentShape(.rect(cornerRadius: 12))
        .task { await VideoDurationCache.shared.load(for: item.video) }
    }

    private var thumbnail: some View {
        VideoThumbnail(video: item.video)
            .aspectRatio(5 / 3, contentMode: .fit)
            .clipShape(.rect(cornerRadius: 8))
            // level sits on the picture, so the card stays short
            .overlay(alignment: .topTrailing) {
                DifficultyTag(level: item.video.level)
                    .padding(6)
            }
            .overlay(alignment: .bottom) {
                ThumbnailFooter(fraction: item.progressFraction ?? 0) { DurationBadge(video: item.video) }
                    .padding(4)
            }
    }
}

#Preview {
    VideoGridCard(item: HomeVideoItem(video: PreviewData.sampleVideo,
                                      status: .inProgress(done: 4, total: 18)))
        .frame(width: 180)
}
