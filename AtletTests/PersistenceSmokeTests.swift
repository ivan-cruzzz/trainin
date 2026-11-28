import Foundation
import SwiftData
import Testing
@testable import Atlet

@Suite
struct PersistenceSmokeTests {

    private func makeContainer() throws -> ModelContainer {
        try ModelContainer(
            for: UserProfile.self, Exercise.self, ProgramTemplate.self,
            ProgramDay.self, PlannedExercise.self, WorkoutSession.self,
            SetEntry.self, FoodItem.self, MealEntry.self, SleepRecord.self,
            BodyMeasurement.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }

    @Test func insertAndFetchEveryModel() throws {
        let container = try makeContainer()
        let context = ModelContext(container)
        let cal = Calendar.current

        context.insert(UserProfile(
            isMale: true,
            birthDate: cal.date(from: DateComponents(year: 2000, month: 1, day: 1))!,
            heightCm: 175, activityLevel: 1, workoutsPerWeek: 3,
            targetKcal: 2500, targetProteinG: 140, targetFatG: 70, targetCarbG: 300,
            goalMode: .auto, lastRecalcWeightKg: 70
        ))
        context.insert(Exercise(
            name: "Приседания", muscle: .legs, equipment: .barbell,
            techniqueHint: "Спина прямая, колени в сторону носков", progressionStepKg: 5, isBuiltIn: true
        ))
        let template = ProgramTemplate(name: "Фулбоди A/B", dayDescription: "3 тренировки в неделю")
        let day = ProgramDay(label: "A", order: 0, template: template)
        context.insert(template)
        context.insert(day)
        context.insert(PlannedExercise(sets: 3, repMin: 8, repMax: 12, startWeightKg: 30, day: day, exercise: nil))

        let session = WorkoutSession(startedAt: Date(), finishedAt: nil, dayLabel: "A", isFinished: false, note: "")
        context.insert(session)
        context.insert(SetEntry(index: 0, weightKg: 60, reps: 10, isCompleted: true, session: session, exercise: nil))
        context.insert(SetEntry(index: 1, weightKg: 60, reps: 10, isCompleted: true, session: session, exercise: nil))

        let food = FoodItem(name: "Гречка отварная", kcal100: 110, protein100: 4.2, fat100: 1.1, carb100: 21.3, isPiece: false, isBuiltIn: true, isFavorite: false)
        context.insert(food)
        context.insert(MealEntry(timestamp: Date(), mealType: .lunch, grams: 150, pieces: 1, food: food))

        context.insert(SleepRecord(nightDate: cal.startOfDay(for: Date()), bedTime: nil, wakeTime: nil, durationHours: 7.5, source: .manual, quality: 4))
        context.insert(BodyMeasurement(date: Date(), type: .weight, value: 70.5, source: .manual))

        try context.save()

        #expect(try context.fetchCount(FetchDescriptor<UserProfile>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<Exercise>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<ProgramTemplate>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<ProgramDay>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<PlannedExercise>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<WorkoutSession>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<SetEntry>()) == 2)
        #expect(try context.fetchCount(FetchDescriptor<FoodItem>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<MealEntry>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<SleepRecord>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<BodyMeasurement>()) == 1)
    }

    @Test func sessionTotalVolumeSumsCompletedSets() throws {
        let container = try makeContainer()
        let context = ModelContext(container)
        let session = WorkoutSession(startedAt: Date(), finishedAt: nil, dayLabel: "A", isFinished: false, note: "")
        context.insert(SetEntry(index: 0, weightKg: 60, reps: 10, isCompleted: true, session: session, exercise: nil))
        context.insert(SetEntry(index: 1, weightKg: 60, reps: 10, isCompleted: true, session: session, exercise: nil))
        context.insert(SetEntry(index: 2, weightKg: 60, reps: 10, isCompleted: false, session: session, exercise: nil))
        #expect(session.totalVolumeKg == 1200)
    }

    @Test func mealEntryComputesPortionNutrition() throws {
        let container = try makeContainer()
        let context = ModelContext(container)
        let food = FoodItem(name: "Тест", kcal100: 100, protein100: 10, fat100: 5, carb100: 20, isPiece: false, isBuiltIn: true, isFavorite: false)
        let entry = MealEntry(timestamp: Date(), mealType: .snack, grams: 150, pieces: 1, food: food)
        #expect(entry.kcal == 150)
        #expect(entry.proteinG == 15)
    }
}
