import Foundation
import Testing
@testable import AtletCore

@Suite
struct NutritionCalculatorTests {

    private let anchor = Calendar.current.date(from: DateComponents(year: 2026, month: 11, day: 28))!

    @Test func bmrMaleMifflinStJeor() {
        let bmr = NutritionCalculator.bmr(isMale: true, weightKg: 70, heightCm: 175, ageYears: 25)
        #expect(abs(bmr - 1673.75) < 0.01)
    }

    @Test func bmrFemaleMifflinStJeor() {
        let bmr = NutritionCalculator.bmr(isMale: false, weightKg: 70, heightCm: 175, ageYears: 25)
        #expect(abs(bmr - 1507.75) < 0.01)
    }

    @Test func targetsMaleStandardProfile() {
        let t = NutritionCalculator.targets(isMale: true, weightKg: 70, heightCm: 175, ageYears: 25, activityLevel: 1)
        let expectedKcal = 1673.75 * 1.375 + 300
        #expect(abs(t.kcal - expectedKcal) < 0.01)
        #expect(t.proteinG == 140)
        #expect(t.fatG == 70)
        let expectedCarb = (expectedKcal - 4 * 140 - 9 * 70) / 4
        #expect(abs(t.carbG - expectedCarb) < 0.01)
    }

    @Test func ageYearsCountsBirthdayPassed() {
        let birth = Calendar.current.date(from: DateComponents(year: 2000, month: 6, day: 15))!
        #expect(NutritionCalculator.ageYears(from: birth, at: anchor) == 26)
    }

    @Test func ageYearsOnBirthdayCountsAsNewAge() {
        let birth = Calendar.current.date(from: DateComponents(year: 2000, month: 11, day: 28))!
        #expect(NutritionCalculator.ageYears(from: birth, at: anchor) == 26)
    }

    @Test func shouldRecalcAtTwoKgOrMore() {
        let c = NutritionCalculator.self
        #expect(!c.shouldRecalcNutrition(lastRecalcWeightKg: 70, currentWeightKg: 71.9))
        #expect(c.shouldRecalcNutrition(lastRecalcWeightKg: 70, currentWeightKg: 72.0))
        #expect(c.shouldRecalcNutrition(lastRecalcWeightKg: 70, currentWeightKg: 68.0))
        #expect(!c.shouldRecalcNutrition(lastRecalcWeightKg: 70, currentWeightKg: 71.0))
    }

    @Test func activityLevelClampedToRange() {
        let t = NutritionCalculator.targets(isMale: true, weightKg: 70, heightCm: 175, ageYears: 25, activityLevel: 7)
        let expectedKcal = 1673.75 * 1.725 + 300
        #expect(abs(t.kcal - expectedKcal) < 0.01)
    }
}
