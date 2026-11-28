import Foundation

/// Статистика тренировок по спеке §6.5: недельный объём и серия недель.
public enum VolumeStats {

    public static func weeklyVolume(
        sessions: [(date: Date, volumeKg: Double)],
        calendar: Calendar
    ) -> [VolumePoint] {
        var sums: [Date: Double] = [:]
        for session in sessions {
            guard let interval = calendar.dateInterval(of: .weekOfYear, for: session.date) else { continue }
            sums[interval.start, default: 0] += session.volumeKg
        }
        return sums
            .map { VolumePoint(weekStart: $0.key, volumeKg: $0.value) }
            .sorted { $0.weekStart < $1.weekStart }
    }

    public static func streakWeeks(
        sessionDates: [Date],
        calendar: Calendar,
        requiredPerWeek: Int = 2,
        anchor: Date? = nil
    ) -> Int {
        let now = anchor ?? Date()
        var counts: [Date: Int] = [:]
        for d in sessionDates {
            guard let interval = calendar.dateInterval(of: .weekOfYear, for: d) else { continue }
            counts[interval.start, default: 0] += 1
        }

        let currentWeekStart = calendar.dateInterval(of: .weekOfYear, for: now)?.start
        var cursor = now
        var streak = 0
        var skippedCurrentWeek = false

        while true {
            guard let interval = calendar.dateInterval(of: .weekOfYear, for: cursor),
                  let prev = calendar.date(byAdding: .weekOfYear, value: -1, to: cursor)
            else { break }
            let count = counts[interval.start] ?? 0
            if count >= requiredPerWeek {
                streak += 1
                cursor = prev
            } else if streak == 0, interval.start == currentWeekStart, !skippedCurrentWeek {
                // Текущая неделя ещё не завершена: смотрим на предыдущие, не обрывая серию.
                skippedCurrentWeek = true
                cursor = prev
            } else {
                break
            }
        }
        return streak
    }
}

public struct VolumePoint: Equatable, Sendable {
    public let weekStart: Date
    public let volumeKg: Double

    public init(weekStart: Date, volumeKg: Double) {
        self.weekStart = weekStart
        self.volumeKg = volumeKg
    }
}
