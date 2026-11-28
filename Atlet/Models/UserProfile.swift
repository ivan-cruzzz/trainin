import AtletCore
import Foundation
import SwiftData

@Model
final class UserProfile {
    var isMale: Bool
    var birthDate: Date
    var heightCm: Double
    var activityLevel: Int
    var workoutsPerWeek: Int
    var targetKcal: Double
    var targetProteinG: Double
    var targetFatG: Double
    var targetCarbG: Double
    var goalMode: GoalMode
    var lastRecalcWeightKg: Double

    init(
        isMale: Bool,
        birthDate: Date,
        heightCm: Double,
        activityLevel: Int,
        workoutsPerWeek: Int,
        targetKcal: Double,
        targetProteinG: Double,
        targetFatG: Double,
        targetCarbG: Double,
        goalMode: GoalMode,
        lastRecalcWeightKg: Double
    ) {
        self.isMale = isMale
        self.birthDate = birthDate
        self.heightCm = heightCm
        self.activityLevel = activityLevel
        self.workoutsPerWeek = workoutsPerWeek
        self.targetKcal = targetKcal
        self.targetProteinG = targetProteinG
        self.targetFatG = targetFatG
        self.targetCarbG = targetCarbG
        self.goalMode = goalMode
        self.lastRecalcWeightKg = lastRecalcWeightKg
    }
}
