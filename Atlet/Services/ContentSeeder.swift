import AtletCore
import Foundation
import SwiftData

/// Идемпотентный сидинг встроенного контента при первом запуске (спека §5).
enum ContentSeeder {

    static func seedIfNeeded(context: ModelContext) {
        seedExercises(context: context)
        seedFoods(context: context)
        seedProgram(context: context)
    }

    private static func seedExercises(context: ModelContext) {
        let existing = (try? context.fetch(FetchDescriptor<Exercise>())) ?? []
        guard existing.isEmpty else { return }
        for seed in ExerciseCatalog.all {
            context.insert(Exercise(
                name: seed.name, muscle: seed.muscle, equipment: seed.equipment,
                techniqueHint: seed.hint, progressionStepKg: seed.stepKg, isBuiltIn: true
            ))
        }
    }

    private static func seedFoods(context: ModelContext) {
        let existing = (try? context.fetch(FetchDescriptor<FoodItem>())) ?? []
        guard existing.isEmpty else { return }
        for seed in FoodCatalog.all {
            context.insert(FoodItem(
                name: seed.name, kcal100: seed.kcal100, protein100: seed.p100,
                fat100: seed.f100, carb100: seed.c100, isPiece: seed.isPiece,
                isBuiltIn: true, isFavorite: false
            ))
        }
    }

    private static func seedProgram(context: ModelContext) {
        let programName = "Фулбоди A/B"
        var templateDescriptor = FetchDescriptor<ProgramTemplate>()
        templateDescriptor.predicate = #Predicate { $0.name == programName }
        let existing = (try? context.fetch(templateDescriptor)) ?? []
        guard existing.isEmpty else { return }

        let template = ProgramTemplate(name: programName, dayDescription: "Фулбоди, 3 тренировки в неделю, чередование A/B")
        context.insert(template)
        seedDay(context: context, template: template, label: "A", order: 0, items: dayA)
        seedDay(context: context, template: template, label: "B", order: 1, items: dayB)
    }

    private static let dayA: [(name: String, sets: Int, repMin: Int, repMax: Int, start: Double)] = [
        ("Приседания со штангой", 3, 8, 12, 30),
        ("Жим штанги лёжа", 3, 8, 12, 25),
        ("Тяга верхнего блока к груди", 3, 10, 12, 25),
        ("Сгибание ног лёжа", 3, 12, 12, 15),
        ("Планка", 3, 0, 45, 0),
    ]

    private static let dayB: [(name: String, sets: Int, repMin: Int, repMax: Int, start: Double)] = [
        ("Становая тяга на прямых ногах", 3, 8, 12, 30),
        ("Жим штанги стоя над головой", 3, 8, 12, 20),
        ("Тяга штанги в наклоне", 3, 8, 12, 25),
        ("Отжимания на брусьях", 3, 10, 12, 0),
        ("Подъём на носки стоя в тренажёре", 3, 15, 15, 20),
    ]

    private static func seedDay(
        context: ModelContext,
        template: ProgramTemplate,
        label: String,
        order: Int,
        items: [(name: String, sets: Int, repMin: Int, repMax: Int, start: Double)]
    ) {
        let day = ProgramDay(label: label, order: order, template: template)
        context.insert(day)
        for item in items {
            var descriptor = FetchDescriptor<Exercise>()
            let name = item.name
            descriptor.predicate = #Predicate { $0.name == name && $0.isBuiltIn }
            let exercise = (try? context.fetch(descriptor))?.first
            context.insert(PlannedExercise(
                sets: item.sets, repMin: item.repMin, repMax: item.repMax,
                startWeightKg: item.start, day: day, exercise: exercise
            ))
        }
    }
}
