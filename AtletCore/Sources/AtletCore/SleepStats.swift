import Foundation

/// Точка ночного сна для статистики.
public struct SleepPoint: Sendable {
    public let nightDate: Date
    public let hours: Double
    public let source: SleepSource

    public init(nightDate: Date, hours: Double, source: SleepSource) {
        self.nightDate = nightDate
        self.hours = hours
        self.source = source
    }
}

/// Аналитика сна (спека §6.4): средняя за неделю, сравнение перед тренировками.
public enum SleepStats {

    public static func weeklyAverage(records: [SleepPoint], calendar: Calendar, anchor: Date) -> Double? {
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: anchor) ?? anchor
        let recent = records.filter { $0.nightDate >= weekAgo && $0.nightDate <= anchor }
        guard !recent.isEmpty else { return nil }
        return recent.map(\.hours).reduce(0, +) / Double(recent.count)
    }

    /// Ночь N относится к «перед тренировкой», если день N+1 — тренировочный.
    public static func comparison(records: [SleepPoint], trainingDates: [Date], calendar: Calendar) -> String? {
        let training = Set(trainingDates.map { calendar.startOfDay(for: $0) })
        var beforeTraining: [Double] = []
        var beforeRest: [Double] = []
        for record in records {
            let nextDay = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: record.nightDate)) ?? record.nightDate
            if training.contains(nextDay) {
                beforeTraining.append(record.hours)
            } else {
                beforeRest.append(record.hours)
            }
        }
        guard beforeTraining.count >= 2, beforeRest.count >= 2 else { return nil }
        let avgTraining = beforeTraining.reduce(0, +) / Double(beforeTraining.count)
        let avgRest = beforeRest.reduce(0, +) / Double(beforeRest.count)
        let format: (Double) -> String = { value in
            String(format: "%.1f", value).replacingOccurrences(of: ".", with: ",")
        }
        return "Перед тренировками: \(format(avgTraining)) ч · Перед отдыхом: \(format(avgRest)) ч"
    }
}
