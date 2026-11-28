import Foundation

public enum MuscleGroup: String, Codable, CaseIterable, Sendable {
    case chest, back, legs, shoulders, arms, core

    public var displayName: String {
        switch self {
        case .chest: "Грудь"
        case .back: "Спина"
        case .legs: "Ноги"
        case .shoulders: "Плечи"
        case .arms: "Руки"
        case .core: "Пресс"
        }
    }
}

public enum EquipmentType: String, Codable, CaseIterable, Sendable {
    case barbell, dumbbell, cable, machine, bodyweight

    public var displayName: String {
        switch self {
        case .barbell: "Штанга"
        case .dumbbell: "Гантели"
        case .cable: "Блок"
        case .machine: "Тренажёр"
        case .bodyweight: "Свой вес"
        }
    }
}

public enum MealType: String, Codable, CaseIterable, Sendable {
    case breakfast, lunch, dinner, snack

    public var displayName: String {
        switch self {
        case .breakfast: "Завтрак"
        case .lunch: "Обед"
        case .dinner: "Ужин"
        case .snack: "Перекус"
        }
    }
}

public enum SleepSource: String, Codable, Sendable {
    case manual, healthKit
}

public enum MeasurementSource: String, Codable, Sendable {
    case manual, healthKit
}

public enum MeasurementType: String, Codable, CaseIterable, Sendable {
    case weight, chest, waist, hips, arms, shoulders

    public var displayName: String {
        switch self {
        case .weight: "Вес"
        case .chest: "Грудь"
        case .waist: "Талия"
        case .hips: "Бёдра"
        case .arms: "Руки"
        case .shoulders: "Плечи"
        }
    }
}

public enum GoalMode: String, Codable, Sendable {
    case auto, manual
}
