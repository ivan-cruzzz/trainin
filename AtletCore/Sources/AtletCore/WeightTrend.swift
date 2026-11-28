import Foundation

/// Тренд веса (спека §6.5): скользящее среднее и изменение за N дней.
public enum WeightTrend {

    public static func movingAverage(
        points: [(date: Date, kg: Double)],
        windowDays: Int = 7,
        calendar: Calendar
    ) -> [(date: Date, avg: Double)] {
        let sorted = points.sorted { $0.date < $1.date }
        let half = Double(windowDays) / 2
        return sorted.map { point in
            let windowStart = point.date.addingTimeInterval(-half * 86_400)
            let windowEnd = point.date.addingTimeInterval(half * 86_400)
            let inWindow = sorted.filter { $0.date >= windowStart && $0.date <= windowEnd }
            let avg = inWindow.map(\.kg).reduce(0, +) / Double(max(inWindow.count, 1))
            return (date: point.date, avg: avg)
        }
    }

    /// Разница между ближайшей точкой к anchor и ближайшей к anchor − days.
    public static func delta(
        days: Int,
        points: [(date: Date, kg: Double)],
        calendar: Calendar,
        anchor: Date
    ) -> Double? {
        let sorted = points.sorted { $0.date < $1.date }
        let target = calendar.date(byAdding: .day, value: -days, to: anchor) ?? anchor
        guard let now = sorted.last(where: { $0.date <= anchor }) else { return nil }
        guard let before = sorted.last(where: { $0.date <= target }) else { return nil }
        return now.kg - before.kg
    }
}
