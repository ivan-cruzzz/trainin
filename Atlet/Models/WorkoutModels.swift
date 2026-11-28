import Foundation
import SwiftData

@Model
final class WorkoutSession {
    var startedAt: Date
    var finishedAt: Date?
    var dayLabel: String?
    var isFinished: Bool
    var note: String
    @Relationship(deleteRule: .cascade, inverse: \SetEntry.session)
    var sets: [SetEntry] = []

    /// Суммарный объём: кг × повторы по выполненным подходам.
    var totalVolumeKg: Double {
        sets.filter(\.isCompleted).reduce(0) { $0 + $1.weightKg * Double($1.reps) }
    }

    init(
        startedAt: Date,
        finishedAt: Date?,
        dayLabel: String?,
        isFinished: Bool,
        note: String
    ) {
        self.startedAt = startedAt
        self.finishedAt = finishedAt
        self.dayLabel = dayLabel
        self.isFinished = isFinished
        self.note = note
    }
}

@Model
final class SetEntry {
    var index: Int
    var weightKg: Double
    var reps: Int
    var isCompleted: Bool
    var session: WorkoutSession?
    var exercise: Exercise?

    init(
        index: Int,
        weightKg: Double,
        reps: Int,
        isCompleted: Bool,
        session: WorkoutSession?,
        exercise: Exercise?
    ) {
        self.index = index
        self.weightKg = weightKg
        self.reps = reps
        self.isCompleted = isCompleted
        self.session = session
        self.exercise = exercise
    }
}
