import Foundation

/// Answers "what did the user watch, and when?"
/// Plain Swift with no UI, so the score card (step 7) can reuse the streak.
struct StudyHistory {
    // videoID -> every day (midnight) that video was watched
    private var daysByVideo: [String: Set<Date>] = [:]
    private let calendar = Calendar.current

    init(progress: [VideoProgress], sessions: [VideoSession]) {
        for record in progress {
            daysByVideo[record.videoID, default: []].formUnion(record.watchedDays)
        }
        // Sessions saved before VideoProgress existed still count
        for session in sessions {
            daysByVideo[session.videoID, default: []].insert(calendar.startOfDay(for: session.date))
        }
    }

    func hasWatched(_ videoID: String) -> Bool {
        daysByVideo[videoID] != nil
    }

    func watched(_ videoID: String, on date: Date) -> Bool {
        daysByVideo[videoID]?.contains(calendar.startOfDay(for: date)) ?? false
    }

    func lastWatched(_ videoID: String) -> Date {
        daysByVideo[videoID]?.max() ?? .distantPast
    }

    /// Days on which at least one video was watched.
    var studyDays: Set<Date> {
        daysByVideo.values.reduce(into: []) { $0.formUnion($1) }
    }

    /// Number of days in a row, counting back from today.
    /// If today has no activity yet we count from yesterday, so the
    /// streak doesn't drop to 0 every morning.
    func currentStreak(today: Date = Date()) -> Int {
        let days = studyDays
        var day = calendar.startOfDay(for: today)
        if !days.contains(day) { day = previousDay(day) }

        var streak = 0
        while days.contains(day) {
            streak += 1
            day = previousDay(day)
        }
        return streak
    }

    private func previousDay(_ day: Date) -> Date {
        calendar.date(byAdding: .day, value: -1, to: day)!
    }
}
