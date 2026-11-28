import SwiftData

/// Единый список моделей контейнера SwiftData (спека §5).
enum AppModelContainer {
    static let models: [any PersistentModel.Type] = [
        UserProfile.self, Exercise.self, ProgramTemplate.self,
        ProgramDay.self, PlannedExercise.self, WorkoutSession.self,
        SetEntry.self, FoodItem.self, MealEntry.self,
        SleepRecord.self, BodyMeasurement.self,
    ]
}
