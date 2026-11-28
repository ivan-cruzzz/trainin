import Testing
@testable import AtletCore

@Suite
struct OneRepMaxTests {

    @Test func epleySingleRepEqualsWeight() {
        #expect(OneRepMax.epley(weightKg: 100, reps: 1) == 100)
    }

    @Test func epleyZeroRepsIsZero() {
        #expect(OneRepMax.epley(weightKg: 100, reps: 0) == 0)
    }

    @Test func epleyNegativeWeightIsZero() {
        #expect(OneRepMax.epley(weightKg: -5, reps: 10) == 0)
    }

    @Test func epleyTenRepsSixtyKg() {
        #expect(abs(OneRepMax.epley(weightKg: 60, reps: 10) - 80) < 0.01)
    }
}
