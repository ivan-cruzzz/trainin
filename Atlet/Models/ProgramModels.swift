import Foundation
import SwiftData

@Model
final class ProgramTemplate {
    var name: String
    var dayDescription: String
    @Relationship(deleteRule: .cascade, inverse: \ProgramDay.template)
    var days: [ProgramDay] = []

    init(name: String, dayDescription: String) {
        self.name = name
        self.dayDescription = dayDescription
    }
}

@Model
final class ProgramDay {
    var label: String
    var order: Int
    var template: ProgramTemplate?
    @Relationship(deleteRule: .cascade, inverse: \PlannedExercise.day)
    var planned: [PlannedExercise] = []

    init(label: String, order: Int, template: ProgramTemplate?) {
        self.label = label
        self.order = order
        self.template = template
    }
}

@Model
final class PlannedExercise {
    var sets: Int
    var repMin: Int
    var repMax: Int
    var startWeightKg: Double
    var day: ProgramDay?
    var exercise: Exercise?

    init(sets: Int, repMin: Int, repMax: Int, startWeightKg: Double, day: ProgramDay?, exercise: Exercise?) {
        self.sets = sets
        self.repMin = repMin
        self.repMax = repMax
        self.startWeightKg = startWeightKg
        self.day = day
        self.exercise = exercise
    }
}
