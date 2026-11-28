import Foundation
import Testing
@testable import AtletCore

@Suite
struct VolumeStatsTests {

    private func makeCalendar() -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.firstWeekday = 2
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    private func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12) -> Date {
        var dc = DateComponents()
        dc.year = y; dc.month = m; dc.day = d; dc.hour = h
        dc.timeZone = TimeZone(identifier: "UTC")
        return Calendar(identifier: .gregorian).date(from: dc)!
    }

    @Test func sameWeekSessionsMergeIntoOnePoint() {
        let cal = makeCalendar()
        let pts = VolumeStats.weeklyVolume(
            sessions: [(date: date(2025, 3, 3), volumeKg: 1000), (date: date(2025, 3, 5), volumeKg: 500)],
            calendar: cal
        )
        #expect(pts.count == 1)
        #expect(pts[0].volumeKg == 1500)
    }

    @Test func crossYearWeekBoundarySplitsPoints() {
        let cal = makeCalendar()
        let pts = VolumeStats.weeklyVolume(
            sessions: [(date: date(2024, 12, 28), volumeKg: 800), (date: date(2024, 12, 30), volumeKg: 400)],
            calendar: cal
        )
        #expect(pts.count == 2)
        #expect(pts[0].volumeKg == 800)
        #expect(pts[1].volumeKg == 400)
    }

    @Test func emptyInputGivesEmptyOutput() {
        let pts = VolumeStats.weeklyVolume(sessions: [], calendar: makeCalendar())
        #expect(pts.isEmpty)
    }

    @Test func streakTwoThisWeekIsOne() {
        let cal = makeCalendar()
        let anchor = date(2025, 3, 7)
        let s = VolumeStats.streakWeeks(sessionDates: [date(2025, 3, 3), date(2025, 3, 5)], calendar: cal, anchor: anchor)
        #expect(s == 1)
    }

    @Test func streakTwoThisAndTwoLastWeekIsTwo() {
        let cal = makeCalendar()
        let anchor = date(2025, 3, 7)
        let s = VolumeStats.streakWeeks(
            sessionDates: [date(2025, 3, 3), date(2025, 3, 5), date(2025, 2, 24), date(2025, 2, 26)],
            calendar: cal, anchor: anchor
        )
        #expect(s == 2)
    }

    @Test func streakBrokenByIncompleteLastWeek() {
        let cal = makeCalendar()
        let anchor = date(2025, 3, 7)
        let s = VolumeStats.streakWeeks(
            sessionDates: [date(2025, 3, 3), date(2025, 3, 5), date(2025, 2, 24)],
            calendar: cal, anchor: anchor
        )
        #expect(s == 1)
    }

    @Test func streakEmptyIsZero() {
        let cal = makeCalendar()
        let s = VolumeStats.streakWeeks(sessionDates: [], calendar: cal, anchor: date(2025, 3, 7))
        #expect(s == 0)
    }
}
