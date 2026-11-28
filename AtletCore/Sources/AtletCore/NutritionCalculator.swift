import Foundation

/// Расчёт норм питания по спеке §6.3: Миффлин-Сан Жеор + активность + профицит.
public enum NutritionCalculator {

    public static let activityMultipliers: [Double] = [1.2, 1.375, 1.55, 1.6375, 1.725]

    public static func ageYears(from birthDate: Date, at date: Date) -> Int {
        let cal = Calendar.current
        return cal.dateComponents([.year], from: cal.startOfDay(for: birthDate), to: cal.startOfDay(for: date)).year ?? 0
    }

    public static func bmr(isMale: Bool, weightKg: Double, heightCm: Double, ageYears: Int) -> Double {
        // Миффлин-Сан Жеор: 10*вес + 6.25*рост - 5*возраст, муж +5 / жен -161.
        let base = 10 * weightKg + 6.25 * heightCm - 5 * Double(ageYears)
        return isMale ? base + 5 : base - 161
    }

    public static func targets(
        isMale: Bool,
        weightKg: Double,
        heightCm: Double,
        ageYears: Int,
        activityLevel: Int,
        surplusKcal: Double = 300
    ) -> NutritionTargets {
        let clampedLevel = min(max(activityLevel, 0), activityMultipliers.count - 1)
        let bmrValue = bmr(isMale: isMale, weightKg: weightKg, heightCm: heightCm, ageYears: ageYears)
        let kcal = bmrValue * activityMultipliers[clampedLevel] + surplusKcal
        let protein = weightKg * 2
        let fat = weightKg * 1
        let carb = max(0, (kcal - 4 * protein - 9 * fat) / 4)
        return NutritionTargets(kcal: kcal, proteinG: protein, fatG: fat, carbG: carb)
    }

    public static func shouldRecalcNutrition(
        lastRecalcWeightKg: Double,
        currentWeightKg: Double,
        deltaKg: Double = 2.0
    ) -> Bool {
        abs(currentWeightKg - lastRecalcWeightKg) >= deltaKg
    }
}

/// Целевые значения КБЖУ на день.
public struct NutritionTargets: Equatable, Sendable {
    public let kcal: Double
    public let proteinG: Double
    public let fatG: Double
    public let carbG: Double

    public init(kcal: Double, proteinG: Double, fatG: Double, carbG: Double) {
        self.kcal = kcal
        self.proteinG = proteinG
        self.fatG = fatG
        self.carbG = carbG
    }
}
