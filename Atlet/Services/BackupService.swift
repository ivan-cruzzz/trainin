import AtletCore
import Foundation
import SwiftData

// MARK: - DTO (version 1)

struct ProfileDTO: Codable {
    var isMale: Bool
    var birthDate: Date
    var heightCm: Double
    var activityLevel: Int
    var workoutsPerWeek: Int
    var targetKcal: Double
    var targetProteinG: Double
    var targetFatG: Double
    var targetCarbG: Double
    var goalMode: GoalMode
    var lastRecalcWeightKg: Double
}

struct ExerciseDTO: Codable {
    var name: String
    var muscle: MuscleGroup
    var equipment: EquipmentType
    var techniqueHint: String
    var progressionStepKg: Double
}

struct SetDTO: Codable {
    var index: Int
    var weightKg: Double
    var reps: Int
    var isCompleted: Bool
    var exerciseName: String?
}

struct SessionDTO: Codable {
    var startedAt: Date
    var finishedAt: Date?
    var dayLabel: String?
    var isFinished: Bool
    var note: String
    var sets: [SetDTO]
}

struct FoodDTO: Codable {
    var name: String
    var kcal100: Double
    var protein100: Double
    var fat100: Double
    var carb100: Double
    var isPiece: Bool
    var isFavorite: Bool
}

struct MealDTO: Codable {
    var timestamp: Date
    var mealType: MealType
    var grams: Double
    var pieces: Double
    var foodName: String?
}

struct SleepDTO: Codable {
    var nightDate: Date
    var bedTime: Date?
    var wakeTime: Date?
    var durationHours: Double
    var source: SleepSource
    var quality: Int?
}

struct MeasurementDTO: Codable {
    var date: Date
    var type: MeasurementType
    var value: Double
    var source: MeasurementSource
}

struct BackupFile: Codable {
    var version: Int = 1
    var exportedAt: Date = Date()
    var profile: [ProfileDTO]?
    var exercises: [ExerciseDTO]?
    var sessions: [SessionDTO]?
    var meals: [MealDTO]?
    var foods: [FoodDTO]?
    var sleeps: [SleepDTO]?
    var measurements: [MeasurementDTO]?
}

/// Экспорт/импорт пользовательских данных в JSON (спека §6.6).
/// Встроенный контент (упражнения/продукты) не экспортируется и не удаляется.
enum BackupService {

    static func exportData(context: ModelContext) throws -> Data {
        var file = BackupFile()

        if let p = try context.fetch(FetchDescriptor<UserProfile>()).first {
            file.profile = [ProfileDTO(
                isMale: p.isMale, birthDate: p.birthDate, heightCm: p.heightCm,
                activityLevel: p.activityLevel, workoutsPerWeek: p.workoutsPerWeek,
                targetKcal: p.targetKcal, targetProteinG: p.targetProteinG,
                targetFatG: p.targetFatG, targetCarbG: p.targetCarbG,
                goalMode: p.goalMode, lastRecalcWeightKg: p.lastRecalcWeightKg
            )]
        }

        let customExercises = try context.fetch(FetchDescriptor<Exercise>()).filter { !$0.isBuiltIn }
        file.exercises = customExercises.map { e in
            ExerciseDTO(name: e.name, muscle: e.muscle, equipment: e.equipment,
                        techniqueHint: e.techniqueHint, progressionStepKg: e.progressionStepKg)
        }

        let sessions = try context.fetch(FetchDescriptor<WorkoutSession>())
        file.sessions = sessions.map { s in
            SessionDTO(
                startedAt: s.startedAt, finishedAt: s.finishedAt, dayLabel: s.dayLabel,
                isFinished: s.isFinished, note: s.note,
                sets: s.sets.sorted { $0.index < $1.index }.map { st in
                    SetDTO(index: st.index, weightKg: st.weightKg, reps: st.reps,
                           isCompleted: st.isCompleted, exerciseName: st.exercise?.name)
                }
            )
        }

        let customFoods = try context.fetch(FetchDescriptor<FoodItem>()).filter { !$0.isBuiltIn }
        file.foods = customFoods.map { f in
            FoodDTO(name: f.name, kcal100: f.kcal100, protein100: f.protein100,
                    fat100: f.fat100, carb100: f.carb100, isPiece: f.isPiece, isFavorite: f.isFavorite)
        }

        let meals = try context.fetch(FetchDescriptor<MealEntry>())
        file.meals = meals.map { m in
            MealDTO(timestamp: m.timestamp, mealType: m.mealType, grams: m.grams,
                    pieces: m.pieces, foodName: m.food?.name)
        }

        let sleeps = try context.fetch(FetchDescriptor<SleepRecord>())
        file.sleeps = sleeps.map { s in
            SleepDTO(nightDate: s.nightDate, bedTime: s.bedTime, wakeTime: s.wakeTime,
                     durationHours: s.durationHours, source: s.source, quality: s.quality)
        }

        let measurements = try context.fetch(FetchDescriptor<BodyMeasurement>())
        file.measurements = measurements.map { m in
            MeasurementDTO(date: m.date, type: m.type, value: m.value, source: m.source)
        }

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(file)
    }

    static func importData(_ data: Data, into context: ModelContext) throws {
        // 1. Полный парс ДО любых изменений: битый JSON не трогает данные.
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let file = try decoder.decode(BackupFile.self, from: data)

        // 2. Удаление пользовательских записей (встроенные Exercise/FoodItem сохраняются).
        for p in try context.fetch(FetchDescriptor<UserProfile>()) { context.delete(p) }
        for s in try context.fetch(FetchDescriptor<WorkoutSession>()) { context.delete(s) }
        for m in try context.fetch(FetchDescriptor<MealEntry>()) { context.delete(m) }
        for s in try context.fetch(FetchDescriptor<SleepRecord>()) { context.delete(s) }
        for m in try context.fetch(FetchDescriptor<BodyMeasurement>()) { context.delete(m) }
        var customFood = FetchDescriptor<FoodItem>()
        customFood.predicate = #Predicate { $0.isBuiltIn == false }
        for f in try context.fetch(customFood) { context.delete(f) }
        var customExercise = FetchDescriptor<Exercise>()
        customExercise.predicate = #Predicate { $0.isBuiltIn == false }
        for e in try context.fetch(customExercise) { context.delete(e) }

        // 3. Вставка из DTO.
        if let profile = file.profile?.first {
            context.insert(UserProfile(
                isMale: profile.isMale, birthDate: profile.birthDate, heightCm: profile.heightCm,
                activityLevel: profile.activityLevel, workoutsPerWeek: profile.workoutsPerWeek,
                targetKcal: profile.targetKcal, targetProteinG: profile.targetProteinG,
                targetFatG: profile.targetFatG, targetCarbG: profile.targetCarbG,
                goalMode: profile.goalMode, lastRecalcWeightKg: profile.lastRecalcWeightKg
            ))
        }

        for dto in file.exercises ?? [] {
            context.insert(Exercise(name: dto.name, muscle: dto.muscle, equipment: dto.equipment,
                                    techniqueHint: dto.techniqueHint,
                                    progressionStepKg: dto.progressionStepKg, isBuiltIn: false))
        }

        for dto in file.foods ?? [] {
            context.insert(FoodItem(name: dto.name, kcal100: dto.kcal100, protein100: dto.protein100,
                                    fat100: dto.fat100, carb100: dto.carb100, isPiece: dto.isPiece,
                                    isBuiltIn: false, isFavorite: dto.isFavorite))
        }

        func findExercise(named name: String?) -> Exercise? {
            guard let name else { return nil }
            var d = FetchDescriptor<Exercise>()
            d.predicate = #Predicate { $0.name == name }
            return (try? context.fetch(d))?.first
        }

        for dto in file.sessions ?? [] {
            let session = WorkoutSession(startedAt: dto.startedAt, finishedAt: dto.finishedAt,
                                         dayLabel: dto.dayLabel, isFinished: dto.isFinished, note: dto.note)
            context.insert(session)
            for setDTO in dto.sets {
                context.insert(SetEntry(index: setDTO.index, weightKg: setDTO.weightKg, reps: setDTO.reps,
                                        isCompleted: setDTO.isCompleted, session: session,
                                        exercise: findExercise(named: setDTO.exerciseName)))
            }
        }

        func findFood(named name: String?) -> FoodItem? {
            guard let name else { return nil }
            var d = FetchDescriptor<FoodItem>()
            d.predicate = #Predicate { $0.name == name }
            return (try? context.fetch(d))?.first
        }

        for dto in file.meals ?? [] {
            context.insert(MealEntry(timestamp: dto.timestamp, mealType: dto.mealType, grams: dto.grams,
                                     pieces: dto.pieces, food: findFood(named: dto.foodName)))
        }

        for dto in file.sleeps ?? [] {
            context.insert(SleepRecord(nightDate: dto.nightDate, bedTime: dto.bedTime, wakeTime: dto.wakeTime,
                                       durationHours: dto.durationHours, source: dto.source, quality: dto.quality))
        }

        for dto in file.measurements ?? [] {
            context.insert(BodyMeasurement(date: dto.date, type: dto.type, value: dto.value, source: dto.source))
        }

        // Если save не прошёл — откатываем и удаления, и вставки: данные не теряются частично.
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
