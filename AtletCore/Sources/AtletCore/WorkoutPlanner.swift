import Foundation

/// Расписание тренировок по спеке §6.1: выбранные дни недели и порядок A/B.
public enum WorkoutPlanner {

    public static func scheduledLabel(
        for date: Date,
        trainingWeekdays: Set<Int>,
        labels: [String] = ["A", "B"],
        completedToday: Set<String>,
        calendar: Calendar
    ) -> String? {
        guard trainingWeekdays.contains(calendar.component(.weekday, from: date)) else { return nil }
        return labels.first { !completedToday.contains($0) }
    }
}
