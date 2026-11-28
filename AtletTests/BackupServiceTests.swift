import Foundation
import SwiftData
import Testing
@testable import Atlet

@Suite
struct BackupServiceTests {

    private func makeContext() throws -> ModelContext {
        let container = try ModelContainer(
            for: Schema(AppModelContainer.models),
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        return ModelContext(container)
    }

    private func populate(_ context: ModelContext) throws {
        context.insert(UserProfile(
            isMale: true,
            birthDate: Calendar.current.date(from: DateComponents(year: 2000, month: 1, day: 1))!,
            heightCm: 178, activityLevel: 2, workoutsPerWeek: 3,
            targetKcal: 2700, targetProteinG: 150, targetFatG: 75, targetCarbG: 320,
            goalMode: .auto, lastRecalcWeightKg: 72
        ))
        context.insert(Exercise(name: "Встроенное", muscle: .chest, equipment: .barbell,
                                techniqueHint: "hint", progressionStepKg: 2.5, isBuiltIn: true))
        context.insert(Exercise(name: "Моё упражнение", muscle: .back, equipment: .cable,
                                techniqueHint: "свой", progressionStepKg: 2.5, isBuiltIn: false))
        context.insert(FoodItem(name: "Встроенный продукт", kcal100: 100, protein100: 1, fat100: 1, carb100: 1,
                                isPiece: false, isBuiltIn: true, isFavorite: false))
        context.insert(FoodItem(name: "Мой продукт", kcal100: 200, protein100: 20, fat100: 10, carb100: 30,
                                isPiece: false, isBuiltIn: false, isFavorite: true))
        context.insert(FoodItem(name: "Яйцо моё штучное", kcal100: 90, protein100: 8, fat100: 7, carb100: 1,
                                isPiece: true, isBuiltIn: false, isFavorite: false))
    }

    @Test func roundTripPreservesUserData() throws {
        let source = try makeContext()
        try populate(source)
        let sessions = (0..<2).map { i in
            WorkoutSession(startedAt: Date(timeIntervalSinceNow: Double(-3600 * (i + 1))),
                           finishedAt: Date(timeIntervalSinceNow: Double(-3600 * i)),
                           dayLabel: i == 0 ? "A" : "B", isFinished: true, note: "заметка \(i)")
        }
        for s in sessions { source.insert(s) }
        let exercises = try source.fetch(FetchDescriptor<Exercise>())
        for (i, s) in sessions.enumerated() {
            source.insert(SetEntry(index: 0, weightKg: 60, reps: 10, isCompleted: true, session: s, exercise: exercises.first))
            source.insert(SetEntry(index: 1, weightKg: 62.5, reps: 8, isCompleted: i == 0, session: s, exercise: exercises.last))
        }
        let foods = try source.fetch(FetchDescriptor<FoodItem>()).filter { !$0.isBuiltIn }
        let myFood = foods.first { $0.name == "Мой продукт" }!
        let pieceFood = foods.first { $0.name == "Яйцо моё штучное" }!
        source.insert(MealEntry(timestamp: Date(), mealType: .breakfast, grams: 150, pieces: 1, food: myFood))
        source.insert(MealEntry(timestamp: Date(), mealType: .snack, grams: 100, pieces: 2, food: pieceFood))
        source.insert(MealEntry(timestamp: Date(), mealType: .dinner, grams: 200, pieces: 1, food: nil))
        source.insert(SleepRecord(nightDate: Calendar.current.startOfDay(for: Date()), bedTime: nil, wakeTime: nil,
                                  durationHours: 7.5, source: .manual, quality: 4))
        source.insert(BodyMeasurement(date: Date(), type: .weight, value: 72.5, source: .manual))
        source.insert(BodyMeasurement(date: Date(), type: .arms, value: 34, source: .manual))
        try source.save()

        let data = try BackupService.exportData(context: source)

        let target = try makeContext()
        try BackupService.importData(data, into: target)
        try target.save()

        #expect(try target.fetchCount(FetchDescriptor<UserProfile>()) == 1)
        let importedFoods = try target.fetch(FetchDescriptor<FoodItem>())
        #expect(importedFoods.filter { !$0.isBuiltIn }.count == 2)
        #expect(importedFoods.filter { $0.isBuiltIn }.count == 0)
        #expect(try target.fetchCount(FetchDescriptor<MealEntry>()) == 3)
        #expect(try target.fetchCount(FetchDescriptor<SleepRecord>()) == 1)
        #expect(try target.fetchCount(FetchDescriptor<BodyMeasurement>()) == 2)
        let importedSessions = try target.fetch(FetchDescriptor<WorkoutSession>())
        #expect(importedSessions.count == 2)
        #expect(importedSessions.allSatisfy { $0.sets.count == 2 })
        #expect(importedSessions.allSatisfy { $0.sets.contains { $0.weightKg == 60 && $0.reps == 10 } })
    }

    @Test func corruptJsonThrowsWithoutMutation() throws {
        let context = try makeContext()
        try populate(context)
        try context.save()
        let before = try context.fetchCount(FetchDescriptor<MealEntry>())

        #expect(throws: (any Error).self) {
            try BackupService.importData(Data([0x00, 0x01, 0x02]), into: context)
        }
        #expect(try context.fetchCount(FetchDescriptor<MealEntry>()) == before)
        #expect(try context.fetchCount(FetchDescriptor<UserProfile>()) == 1)
    }

    @Test func exportExcludesBuiltInContent() throws {
        let context = try makeContext()
        try populate(context)
        try context.save()

        let data = try BackupService.exportData(context: context)
        let json = String(decoding: data, as: UTF8.self)
        #expect(!json.contains("Встроенное"))
        #expect(!json.contains("Встроенный продукт"))
        #expect(json.contains("Моё упражнение"))
        #expect(json.contains("Мой продукт"))
    }
}
