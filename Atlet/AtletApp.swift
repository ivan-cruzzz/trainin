import SwiftData
import SwiftUI

@main
struct AtletApp: App {
    var body: some Scene {
        WindowGroup {
            RootTabView()
                .modelContainer(for: [
                    UserProfile.self, Exercise.self, ProgramTemplate.self,
                    ProgramDay.self, PlannedExercise.self, WorkoutSession.self,
                    SetEntry.self, FoodItem.self, MealEntry.self,
                    SleepRecord.self, BodyMeasurement.self,
                ])
        }
    }
}
