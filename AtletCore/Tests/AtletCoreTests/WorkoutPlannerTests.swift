import Foundation
import Testing
@testable import AtletCore

@Suite
struct WorkoutPlannerTests {

    private func makeCalendar() -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 2
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        var dc = DateComponents()
        dc.year = y; dc.month = m; dc.day = d; dc.hour = 12
        dc.timeZone = TimeZone(identifier: "UTC")
        return Calendar(identifier: .gregorian).date(from: dc)!
    }

    @Test func mondayScheduledGivesFirstLabel() {
        let cal = makeCalendar()
        let label = WorkoutPlanner.scheduledLabel(
            for: date(2025, 3, 3), trainingWeekdays: [2, 4, 6], completedToday: [], calendar: cal
        )
        #expect(label == "A")
    }

    @Test func completedLabelAShiftsToB() {
        let cal = makeCalendar()
        let label = WorkoutPlanner.scheduledLabel(
            for: date(2025, 3, 3), trainingWeekdays: [2, 4, 6], completedToday: ["A"], calendar: cal
        )
        #expect(label == "B")
    }

    @Test func allCompletedGivesNil() {
        let cal = makeCalendar()
        let label = WorkoutPlanner.scheduledLabel(
            for: date(2025, 3, 3), trainingWeekdays: [2, 4, 6], completedToday: ["A", "B"], calendar: cal
        )
        #expect(label == nil)
    }

    @Test func nonTrainingDayGivesNil() {
        let cal = makeCalendar()
        let label = WorkoutPlanner.scheduledLabel(
            for: date(2025, 3, 4), trainingWeekdays: [2, 4, 6], completedToday: [], calendar: cal
        )
        #expect(label == nil)
    }
}
