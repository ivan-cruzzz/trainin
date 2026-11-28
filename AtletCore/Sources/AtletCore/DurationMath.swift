import Foundation

/// Математика длительностей сна по спеке §6.4 (сон через полночь).
public enum DurationMath {

    /// Если подъем не позже отбоя, ночь считается переносящей через полночь.
    public static func sleepHours(bedTime: Date, wakeTime: Date) -> Double {
        var diff = wakeTime.timeIntervalSince(bedTime)
        if diff <= 0 { diff += 24 * 3600 }
        return diff / 3600
    }

    public static func nightDate(for wakeTime: Date, calendar: Calendar) -> Date {
        calendar.startOfDay(for: wakeTime)
    }
}
