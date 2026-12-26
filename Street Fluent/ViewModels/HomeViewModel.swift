import Foundation

/// All decisions for the Home tab: which week and day are showing,
/// and which videos belong in the row. HomeView only draws the answers.
@Observable
class HomeViewModel {
    var selectedDate = Date()
    private var weekOffset = 0   // 0 = this week, -1 = last week

    private let repository = VideoRepository.shared
    private let settings = AppSettings.shared
    private let calendar = Calendar.current

    // ----- Calendar

    var weekDays: [Date] {
        let reference = calendar.date(byAdding: .weekOfYear, value: weekOffset, to: Date())!
        let start = calendar.dateInterval(of: .weekOfYear, for: reference)!.start
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    var monthLabel: String {
        weekDays[3].formatted(.dateTime.month(.wide).year()) // middle of the week decides the month
    }

    var canGoToNextWeek: Bool { weekOffset < 0 }

    func showPreviousWeek() { weekOffset -= 1 }

    func showNextWeek() {
        if canGoToNextWeek { weekOffset += 1 }
    }

    // ----- Video row

    /// New user           -> suggested videos
    /// Today, none yet    -> continue watching (unfinished first)
    /// Any other day      -> the videos watched on that day
    func videoSection(progress: [VideoProgress], history: StudyHistory) -> HomeVideoSectionData {
        let videos = repository.videos.filter { $0.language == settings.selectedLanguage }
        let watched = videos
            .filter { history.hasWatched($0.id) }
            .sorted { lastWatched($0, progress, history) > lastWatched($1, progress, history) }

        guard !watched.isEmpty else {
            let featured = videos.filter { $0.isFeatured }
            let suggestions = featured.isEmpty ? videos : featured
            return HomeVideoSectionData(
                title: AppStrings.suggestedVideos,
                items: suggestions.map { HomeVideoItem(video: $0, status: .new) },
                emptyMessage: AppStrings.noVideosYet
            )
        }

        let watchedThatDay = watched.filter { history.watched($0.id, on: selectedDate) }

        if watchedThatDay.isEmpty && calendar.isDateInToday(selectedDate) {
            let items = watched.map { item(for: $0, progress: progress) }
            return HomeVideoSectionData(
                title: AppStrings.continueWatching,
                items: items.filter { !isFinished($0) } + items.filter { isFinished($0) },
                emptyMessage: ""
            )
        }

        return HomeVideoSectionData(
            title: dayTitle,
            items: watchedThatDay.map { item(for: $0, progress: progress) },
            emptyMessage: AppStrings.noVideosOnDay
        )
    }

    private var dayTitle: String {
        if calendar.isDateInToday(selectedDate) { return AppStrings.today }
        if calendar.isDateInYesterday(selectedDate) { return AppStrings.yesterday }
        return selectedDate.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }

    private func item(for video: Video, progress: [VideoProgress]) -> HomeVideoItem {
        // No progress record = finished before resume existed (only finished videos were saved then)
        guard let record = progress.first(where: { $0.videoID == video.id }), !record.isFinished else {
            return HomeVideoItem(video: video, status: .finished)
        }
        return HomeVideoItem(
            video: video,
            status: .inProgress(done: record.dialogueIndex, total: record.dialogueCount)
        )
    }

    private func isFinished(_ item: HomeVideoItem) -> Bool {
        if case .finished = item.status { return true }
        return false
    }

    private func lastWatched(_ video: Video, _ progress: [VideoProgress], _ history: StudyHistory) -> Date {
        // Progress has the exact time; history only knows the day
        progress.first { $0.videoID == video.id }?.lastWatched ?? history.lastWatched(video.id)
    }
}
