import Testing
@testable import AtletCore

@Suite
struct ProgressionServiceTests {

    @Test func emptyHistoryUsesStartWeight() {
        let d = ProgressionService.nextWeight(currentWeightKg: 50, startWeightKg: 40, stepKg: 2.5, repMax: 12, recentSessions: [])
        #expect(d.action == .useStart)
        #expect(d.newWeightKg == 40)
    }

    @Test func allTopSetsIncreaseWeight() {
        let d = ProgressionService.nextWeight(currentWeightKg: 40, startWeightKg: 40, stepKg: 2.5, repMax: 12, recentSessions: [true])
        #expect(d.action == .increase)
        #expect(d.newWeightKg == 42.5)
    }

    @Test func partialCompletionRepeatsWeight() {
        let d = ProgressionService.nextWeight(currentWeightKg: 40, startWeightKg: 40, stepKg: 2.5, repMax: 12, recentSessions: [false])
        #expect(d.action == .repeatWeight)
        #expect(d.newWeightKg == 40)
    }

    @Test func twoFailsInARowTriggersDeload() {
        let d = ProgressionService.nextWeight(currentWeightKg: 100, startWeightKg: 40, stepKg: 2.5, repMax: 8, recentSessions: [false, false])
        #expect(d.action == .deload)
        #expect(d.newWeightKg == 90)
    }

    @Test func deloadRoundsToNearest25() {
        let d = ProgressionService.nextWeight(currentWeightKg: 92, startWeightKg: 40, stepKg: 2.5, repMax: 8, recentSessions: [false, false])
        #expect(d.action == .deload)
        #expect(d.newWeightKg == 82.5)
    }

    @Test func deloadRoundsLightWeightTo175() {
        let d = ProgressionService.nextWeight(currentWeightKg: 20, startWeightKg: 15, stepKg: 2.5, repMax: 8, recentSessions: [false, false])
        #expect(d.action == .deload)
        #expect(d.newWeightKg == 17.5)
    }

    @Test func deloadDoesNotGoBelowMinimum() {
        let d = ProgressionService.nextWeight(currentWeightKg: 20, startWeightKg: 15, stepKg: 2.5, repMax: 8, recentSessions: [false, false], minimumWeightKg: 20)
        #expect(d.action == .deload)
        #expect(d.newWeightKg == 20)
    }

    @Test func oneFailAfterSuccessRepeats() {
        let d = ProgressionService.nextWeight(currentWeightKg: 40, startWeightKg: 40, stepKg: 2.5, repMax: 12, recentSessions: [false, true])
        #expect(d.action == .repeatWeight)
        #expect(d.newWeightKg == 40)
    }

    @Test func dumbbellStepTwoKg() {
        let d = ProgressionService.nextWeight(currentWeightKg: 20, startWeightKg: 15, stepKg: 2, repMax: 12, recentSessions: [true])
        #expect(d.action == .increase)
        #expect(d.newWeightKg == 22)
    }

    @Test func longerHistoryUsesOnlyMostRecent() {
        let d = ProgressionService.nextWeight(currentWeightKg: 45, startWeightKg: 40, stepKg: 2.5, repMax: 12, recentSessions: [true, false, false])
        #expect(d.action == .increase)
        #expect(d.newWeightKg == 47.5)
    }
}
