import Foundation
import Testing
@testable import AtletCore

@Suite
struct DurationMathTests {

    private func at(_ y: Int, _ m: Int, _ d: Int, _ h: Int, _ min: Int) -> Date {
        var dc = DateComponents()
        dc.year = y; dc.month = m; dc.day = d; dc.hour = h; dc.minute = min
        dc.timeZone = TimeZone(identifier: "UTC")
        return Calendar(identifier: .gregorian).date(from: dc)!
    }

    private func makeCalendar() -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    @Test func sleepAcrossMidnightIsPositive() {
        let bed = at(2026, 11, 27, 23, 30)
        let wake = at(2026, 11, 28, 6, 40)
        let hours = DurationMath.sleepHours(bedTime: bed, wakeTime: wake)
        #expect(abs(hours - 7.1667) < 0.01)
    }

    @Test func sleepSameDayComputesDifference() {
        let bed = at(2026, 11, 28, 22, 0)
        let wake = at(2026, 11, 28, 23, 0)
        #expect(abs(DurationMath.sleepHours(bedTime: bed, wakeTime: wake) - 1) < 0.001)
    }

    @Test func equalTimesGetFullDay() {
        let t = at(2026, 11, 28, 8, 0)
        #expect(abs(DurationMath.sleepHours(bedTime: t, wakeTime: t) - 24) < 0.001)
    }

    @Test func nightDateIsStartOfWakeDay() {
        let wake = at(2026, 11, 28, 6, 40)
        let cal = makeCalendar()
        let night = DurationMath.nightDate(for: wake, calendar: cal)
        #expect(night == cal.startOfDay(for: wake))
        #expect(cal.component(.day, from: night) == 28)
    }
}
