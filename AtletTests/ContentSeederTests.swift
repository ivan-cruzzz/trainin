import Foundation
import SwiftData
import Testing
@testable import Atlet

@Suite
struct ContentSeederTests {

    private func makeContext() throws -> ModelContext {
        let container = try ModelContainer(
            for: UserProfile.self, Exercise.self, ProgramTemplate.self,
            ProgramDay.self, PlannedExercise.self, WorkoutSession.self,
            SetEntry.self, FoodItem.self, MealEntry.self, SleepRecord.self,
            BodyMeasurement.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        return ModelContext(container)
    }

    @Test func seedingPopulatesCatalogsAndProgram() throws {
        let context = try makeContext()
        ContentSeeder.seedIfNeeded(context: context)
        try context.save()

        #expect(try context.fetchCount(FetchDescriptor<Exercise>()) >= 50)
        #expect(try context.fetchCount(FetchDescriptor<FoodItem>()) >= 100)
        #expect(try context.fetchCount(FetchDescriptor<ProgramTemplate>()) == 1)
        #expect(try context.fetchCount(FetchDescriptor<ProgramDay>()) == 2)
        #expect(try context.fetchCount(FetchDescriptor<PlannedExercise>()) == 10)
    }

    @Test func seedingTwiceDoesNotDuplicate() throws {
        let context = try makeContext()
        ContentSeeder.seedIfNeeded(context: context)
        try context.save()
        let before = (
            ex: try context.fetchCount(FetchDescriptor<Exercise>()),
            food: try context.fetchCount(FetchDescriptor<FoodItem>()),
            days: try context.fetchCount(FetchDescriptor<ProgramDay>()),
            planned: try context.fetchCount(FetchDescriptor<PlannedExercise>())
        )
        ContentSeeder.seedIfNeeded(context: context)
        try context.save()
        let after = (
            ex: try context.fetchCount(FetchDescriptor<Exercise>()),
            food: try context.fetchCount(FetchDescriptor<FoodItem>()),
            days: try context.fetchCount(FetchDescriptor<ProgramDay>()),
            planned: try context.fetchCount(FetchDescriptor<PlannedExercise>())
        )
        #expect(before.ex == after.ex)
        #expect(before.food == after.food)
        #expect(before.days == after.days)
        #expect(before.planned == after.planned)
    }

    @Test func plannedExercisesLinkToCatalogExercises() throws {
        let context = try makeContext()
        ContentSeeder.seedIfNeeded(context: context)
        let planned = try context.fetch(FetchDescriptor<PlannedExercise>())
        #expect(planned.count == 10)
        #expect(planned.allSatisfy { $0.exercise != nil })
    }
}
