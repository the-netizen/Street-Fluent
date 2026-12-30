import SwiftUI

/// YouTube-style card: large thumbnail with overlaid duration and progress,
/// then title, sentence/word count, and difficulty tag underneath.
struct HomeVideoCard: View {
    let item: HomeVideoItem

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            thumbnailArea

            VStack(alignment: .leading, spacing: 4) {
                Text(item.video.title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)

                HStack {
                    Text(item.video.detailText)
                        .font(.subheadline.weight(.light))

                    Spacer()

                    DifficultyTag(level: item.video.level)
                }
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .padding(.bottom, 14)
        }
        .frame(width: 326, alignment: .leading)
        .background(Color.slate, in: .rect(cornerRadius: 20))
        .task { await VideoDurationCache.shared.load(for: item.video) }
    }

    private var thumbnailArea: some View {
        VideoThumbnail(video: item.video)
            .frame(width: 297, height: 138)
            .clipShape(.rect(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(.white.opacity(0.3), lineWidth: 2))
            .overlay(alignment: .bottom) {
                ThumbnailFooter(video: item.video, fraction: item.progressFraction)
                    .padding(6)
            }
            .padding(.top, 14)
            .frame(maxWidth: .infinity)
    }
}

#Preview {
    ScrollView {
        HomeVideoCard(item: HomeVideoItem(video: PreviewData.sampleVideo, status: .new))
        HomeVideoCard(item: HomeVideoItem(video: PreviewData.sampleVideo,
                                          status: .inProgress(done: 4, total: 18)))
        HomeVideoCard(item: HomeVideoItem(video: PreviewData.sampleVideo, status: .finished))
    }
}
