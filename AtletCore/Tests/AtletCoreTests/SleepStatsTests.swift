import Foundation
import Testing
@testable import AtletCore

@Suite
struct SleepStatsTests {

    private func makeCalendar() -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date {
        var dc = DateComponents()
        dc.year = y; dc.month = m; dc.day = d; dc.hour = 12
        dc.timeZone = TimeZone(identifier: "UTC")
        return Calendar(identifier: .gregorian).date(from: dc)!
    }

    @Test func weeklyAverageOfRecords() {
        let cal = makeCalendar()
        let anchor = date(2025, 3, 7)
        let records: [SleepPoint] = [
            SleepPoint(nightDate: date(2025, 3, 3), hours: 7, source: .manual),
            SleepPoint(nightDate: date(2025, 3, 5), hours: 8, source: .manual),
            SleepPoint(nightDate: date(2025, 2, 20), hours: 5, source: .manual),
        ]
        let avg = SleepStats.weeklyAverage(records: records, calendar: cal, anchor: anchor)
        #expect(abs((avg ?? 0) - 7.5) < 0.01)
    }

    @Test func weeklyAverageEmptyIsNil() {
        let avg = SleepStats.weeklyAverage(records: [], calendar: makeCalendar(), anchor: date(2025, 3, 7))
        #expect(avg == nil)
    }

    @Test func comparisonSplitsTrainingAndRest() {
        let cal = makeCalendar()
        let records: [SleepPoint] = [
            SleepPoint(nightDate: date(2025, 3, 3), hours: 7, source: .manual),
            SleepPoint(nightDate: date(2025, 3, 5), hours: 8, source: .manual),
            SleepPoint(nightDate: date(2025, 3, 4), hours: 6, source: .manual),
            SleepPoint(nightDate: date(2025, 3, 6), hours: 6.4, source: .manual),
        ]
        let training = [date(2025, 3, 4), date(2025, 3, 6)]
        let text = SleepStats.comparison(records: records, trainingDates: training, calendar: cal)
        #expect(text != nil)
        #expect(text?.contains("7,5") == true)
        #expect(text?.contains("6,2") == true)
    }

    @Test func comparisonTooFewRecordsIsNil() {
        let cal = makeCalendar()
        let records: [SleepPoint] = [SleepPoint(nightDate: date(2025, 3, 3), hours: 7, source: .manual)]
        let text = SleepStats.comparison(records: records, trainingDates: [date(2025, 3, 4)], calendar: cal)
        #expect(text == nil)
    }
}
