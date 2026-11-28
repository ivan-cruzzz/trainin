import Foundation
import AtletCore
import SwiftData

@Model
final class Exercise {
    var name: String
    var muscle: MuscleGroup
    var equipment: EquipmentType
    var techniqueHint: String
    var progressionStepKg: Double
    var isBuiltIn: Bool

    init(
        name: String,
        muscle: MuscleGroup,
        equipment: EquipmentType,
        techniqueHint: String,
        progressionStepKg: Double,
        isBuiltIn: Bool
    ) {
        self.name = name
        self.muscle = muscle
        self.equipment = equipment
        self.techniqueHint = techniqueHint
        self.progressionStepKg = progressionStepKg
        self.isBuiltIn = isBuiltIn
    }
}
