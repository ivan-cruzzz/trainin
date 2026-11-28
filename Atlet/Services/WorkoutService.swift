import AtletCore
import Foundation
import Observation
import SwiftData

/// Операции тренировок (спека §6.2): старт/завершение, прогрессия, рекорды.
@Observable
final class WorkoutService {

    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    /// Создаёт сессию и пустые подходы по плану.
    func startSession(dayLabel: String?, plan: [PlannedExercise]) -> WorkoutSession {
        let session = WorkoutSession(startedAt: Date(), finishedAt: nil, dayLabel: dayLabel, isFinished: false, note: "")
        context.insert(session)
        for planned in plan {
            guard let exercise = planned.exercise else { continue }
            let suggested = suggestedWeight(exercise: exercise, plan: planned)
            for index in 0..<max(planned.sets, 1) {
                context.insert(SetEntry(
                    index: index, weightKg: suggested, reps: planned.repMax,
                    isCompleted: false, session: session, exercise: exercise
                ))
            }
        }
        try? context.save()
        return session
    }

    func finish(_ session: WorkoutSession) {
        session.isFinished = true
        session.finishedAt = Date()
        try? context.save()
    }

    /// Все выполненные подходы на верхе диапазона повторов — по последним двум сессиям (свежая первая).
    func lastTwoSessionsAllTop(exercise: Exercise, repMax: Int, before: Date) -> [Bool] {
        let distantPast = Date.distantPast
        var descriptor = FetchDescriptor<SetEntry>()
        descriptor.predicate = #Predicate {
            $0.isCompleted && $0.session?.isFinished == true && $0.session?.startedAt ?? distantPast < before
        }
        descriptor.sortBy = [SortDescriptor(\.session?.startedAt, order: .reverse)]
        guard let entries = try? context.fetch(descriptor) else { return [] }
        let relevant = entries.filter { $0.exercise?.persistentModelID == exercise.persistentModelID }
        var seenSessions: [PersistentIdentifier] = []
        var result: [Bool] = []
        for entry in relevant {
            guard let session = entry.session else { continue }
            let id = session.persistentModelID
            if seenSessions.contains(id) { continue }
            seenSessions.append(id)
            let sessionEntries = relevant.filter { $0.session?.persistentModelID == id }
            result.append(sessionEntries.allSatisfy { $0.reps >= repMax })
            if result.count == 2 { break }
        }
        return result
    }

    /// Вес последнего выполненного подхода упражнения.
    func lastCompletedWeight(exercise: Exercise) -> Double? {
        var descriptor = FetchDescriptor<SetEntry>()
        descriptor.predicate = #Predicate { $0.isCompleted }
        descriptor.sortBy = [SortDescriptor(\.session?.startedAt, order: .reverse)]
        guard let entries = try? context.fetch(descriptor) else { return nil }
        return entries.first { $0.exercise?.persistentModelID == exercise.persistentModelID }?.weightKg
    }

    /// Подсказка веса на следующую тренировку (спека §6.2: автопрогрессия).
    func suggestedWeight(exercise: Exercise, plan: PlannedExercise) -> Double {
        let history = lastTwoSessionsAllTop(exercise: exercise, repMax: plan.repMax, before: Date())
        let current = lastCompletedWeight(exercise: exercise) ?? plan.startWeightKg
        let decision = ProgressionService.nextWeight(
            currentWeightKg: current, startWeightKg: plan.startWeightKg,
            stepKg: exercise.progressionStepKg, repMax: plan.repMax,
            recentSessions: history, minimumWeightKg: 0
        )
        return decision.newWeightKg
    }

    /// Лучший подход: максимум по весу, затем по повторам.
    func bestSet(exercise: Exercise) -> (weight: Double, reps: Int, date: Date)? {
        var descriptor = FetchDescriptor<SetEntry>()
        descriptor.predicate = #Predicate { $0.isCompleted }
        guard let entries = try? context.fetch(descriptor) else { return nil }
        let relevant = entries.filter { $0.exercise?.persistentModelID == exercise.persistentModelID }
        guard let best = relevant.max(by: {
            if $0.weightKg != $1.weightKg { return $0.weightKg < $1.weightKg }
            return $0.reps < $1.reps
        }) else { return nil }
        let date = best.session?.startedAt ?? Date()
        return (weight: best.weightKg, reps: best.reps, date: date)
    }

    /// Оценка 1ПМ по Эпли (спека §6.2).
    func estimated1RM(exercise: Exercise) -> Double {
        guard let best = bestSet(exercise: exercise) else { return 0 }
        return OneRepMax.epley(weightKg: best.weight, reps: best.reps)
    }
}
