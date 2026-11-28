import Foundation
import AtletCore
import SwiftData

@Model
final class FoodItem {
    /// КБЖУ на 100 г, либо на 1 штуку при `isPiece == true`.
    var name: String
    var kcal100: Double
    var protein100: Double
    var fat100: Double
    var carb100: Double
    var isPiece: Bool
    var isBuiltIn: Bool
    var isFavorite: Bool

    init(
        name: String,
        kcal100: Double,
        protein100: Double,
        fat100: Double,
        carb100: Double,
        isPiece: Bool,
        isBuiltIn: Bool,
        isFavorite: Bool
    ) {
        self.name = name
        self.kcal100 = kcal100
        self.protein100 = protein100
        self.fat100 = fat100
        self.carb100 = carb100
        self.isPiece = isPiece
        self.isBuiltIn = isBuiltIn
        self.isFavorite = isFavorite
    }
}

@Model
final class MealEntry {
    var timestamp: Date
    var mealType: MealType
    var grams: Double
    var pieces: Double
    var food: FoodItem?

    init(timestamp: Date, mealType: MealType, grams: Double, pieces: Double, food: FoodItem?) {
        self.timestamp = timestamp
        self.mealType = mealType
        self.grams = grams
        self.pieces = pieces
        self.food = food
    }

    private func portion(_ per100: Double) -> Double {
        guard let food else { return 0 }
        return food.isPiece ? per100 * pieces : per100 * grams / 100
    }

    var kcal: Double { portion(food?.kcal100 ?? 0) }
    var proteinG: Double { portion(food?.protein100 ?? 0) }
    var fatG: Double { portion(food?.fat100 ?? 0) }
    var carbG: Double { portion(food?.carb100 ?? 0) }
}
