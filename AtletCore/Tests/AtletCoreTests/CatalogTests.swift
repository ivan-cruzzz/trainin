import Testing
@testable import AtletCore

@Suite
struct CatalogTests {

    @Test func exerciseCatalogHasAtLeast50UniqueNames() {
        #expect(ExerciseCatalog.all.count >= 50)
        let names = ExerciseCatalog.all.map(\.name)
        #expect(Set(names).count == names.count)
    }

    @Test func foodCatalogHasAtLeast100UniqueNames() {
        #expect(FoodCatalog.all.count >= 100)
        let names = FoodCatalog.all.map(\.name)
        #expect(Set(names).count == names.count)
    }

    @Test func programExercisesExistInCatalog() {
        let catalogNames = Set(ExerciseCatalog.all.map(\.name))
        let programNames = [
            "Приседания со штангой", "Жим штанги лёжа", "Тяга верхнего блока к груди",
            "Сгибание ног лёжа", "Планка", "Становая тяга на прямых ногах",
            "Жим штанги стоя над головой", "Тяга штанги в наклоне",
            "Отжимания на брусьях", "Подъём на носки стоя в тренажёре",
        ]
        for name in programNames {
            #expect(catalogNames.contains(name), "Нет в каталоге: \(name)")
        }
    }

    @Test func foodNutritionValuesAreSane() {
        for food in FoodCatalog.all {
            #expect(food.kcal100 >= 0 && food.kcal100 < 1000)
            #expect(food.p100 >= 0 && food.p100 < 100)
            #expect(food.f100 >= 0 && food.f100 <= 100)
            #expect(food.c100 >= 0 && food.c100 < 100)
        }
    }

    @Test func exerciseStepsArePositive() {
        for ex in ExerciseCatalog.all where ex.equipment != .bodyweight {
            #expect(ex.stepKg > 0, "Шаг прогрессии должен быть > 0: \(ex.name)")
        }
    }
}
