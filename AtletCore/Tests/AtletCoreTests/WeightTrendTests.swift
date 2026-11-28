import Foundation
import Testing
@testable import AtletCore

@Suite
struct WeightTrendTests {

    private func date(_ daysAgo: Int) -> Date {
        Date().addingTimeInterval(Double(-daysAgo) * 86_400)
    }

    private func makeCalendar() -> Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    @Test func movingAverageOverSingleCluster() {
        let points = [(date: date(0), kg: 70.0), (date: date(0), kg: 71.0), (date: date(0), kg: 72.0)]
        let result = WeightTrend.movingAverage(points: points, calendar: makeCalendar())
        #expect(result.count == 3)
        #expect(result.allSatisfy { abs($0.avg - 71.0) < 0.001 })
    }

    @Test func deltaAcrossSevenDays() {
        let points = [(date: date(8), kg: 70.0), (date: date(0), kg: 72.0)]
        let delta = WeightTrend.delta(days: 7, points: points, calendar: makeCalendar(), anchor: date(0))
        #expect(abs((delta ?? 0) - 2.0) < 0.001)
    }

    @Test func deltaNilWithoutOldPoint() {
        let points = [(date: date(2), kg: 72.0)]
        let delta = WeightTrend.delta(days: 7, points: points, calendar: makeCalendar(), anchor: date(0))
        #expect(delta == nil)
    }
}
