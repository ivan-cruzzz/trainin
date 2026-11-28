import AtletCore
import Foundation
import Observation
import SwiftData

/// Доступ к профилю и пересчёт норм питания (спека §6.3).
@Observable
final class ProfileStore {

    private(set) var profile: UserProfile?

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
        profile = (try? context.fetch(FetchDescriptor<UserProfile>()))?.first
    }

    func completeOnboarding(
        isMale: Bool,
        birthDate: Date,
        heightCm: Double,
        weightKg: Double,
        activityLevel: Int,
        workoutsPerWeek: Int
    ) {
        let age = NutritionCalculator.ageYears(from: birthDate, at: Date())
        let targets = NutritionCalculator.targets(
            isMale: isMale, weightKg: weightKg, heightCm: heightCm,
            ageYears: age, activityLevel: activityLevel
        )
        let profile = UserProfile(
            isMale: isMale, birthDate: birthDate, heightCm: heightCm,
            activityLevel: activityLevel, workoutsPerWeek: workoutsPerWeek,
            targetKcal: targets.kcal, targetProteinG: targets.proteinG,
            targetFatG: targets.fatG, targetCarbG: targets.carbG,
            goalMode: .auto, lastRecalcWeightKg: weightKg
        )
        context.insert(profile)
        self.profile = profile
        try? context.save()
    }

    /// Пересчёт норм при изменении веса >= 2 кг (режим «авто»). Возвращает true, если пересчитано.
    @discardableResult
    func recalcTargetsIfNeeded(currentWeightKg: Double) -> Bool {
        guard let profile, profile.goalMode == .auto else { return false }
        guard NutritionCalculator.shouldRecalcNutrition(
            lastRecalcWeightKg: profile.lastRecalcWeightKg, currentWeightKg: currentWeightKg
        ) else { return false }

        let age = NutritionCalculator.ageYears(from: profile.birthDate, at: Date())
        let targets = NutritionCalculator.targets(
            isMale: profile.isMale, weightKg: currentWeightKg, heightCm: profile.heightCm,
            ageYears: age, activityLevel: profile.activityLevel
        )
        profile.targetKcal = targets.kcal
        profile.targetProteinG = targets.proteinG
        profile.targetFatG = targets.fatG
        profile.targetCarbG = targets.carbG
        profile.lastRecalcWeightKg = currentWeightKg
        try? context.save()
        return true
    }

    /// Принудительный пересчёт норм без порога в 2 кг (правка профиля, спека §6.6).
    func forceRecalc(currentWeightKg: Double) {
        guard let profile, profile.goalMode == .auto else { return }
        let age = NutritionCalculator.ageYears(from: profile.birthDate, at: Date())
        let targets = NutritionCalculator.targets(
            isMale: profile.isMale, weightKg: currentWeightKg, heightCm: profile.heightCm,
            ageYears: age, activityLevel: profile.activityLevel
        )
        profile.targetKcal = targets.kcal
        profile.targetProteinG = targets.proteinG
        profile.targetFatG = targets.fatG
        profile.targetCarbG = targets.carbG
        profile.lastRecalcWeightKg = currentWeightKg
        try? context.save()
    }

    func setGoalMode(_ mode: GoalMode) {
        profile?.goalMode = mode
        try? context.save()
    }

    func setManualTargets(kcal: Double, protein: Double, fat: Double, carbs: Double) {
        guard let profile else { return }
        profile.targetKcal = kcal
        profile.targetProteinG = protein
        profile.targetFatG = fat
        profile.targetCarbG = carbs
        try? context.save()
    }
}
