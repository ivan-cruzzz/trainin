import SwiftData
import SwiftUI

/// Свободная тренировка: мультивыбор упражнений (спека §6.2).
struct FreeWorkoutPickerView: View {

    @Environment(\.modelContext) private var modelContext
    @Query private var exercises: [Exercise]
    @State private var selected: Set<PersistentIdentifier> = []

    var body: some View {
        List {
            ForEach(MuscleGroup.allCases, id: \.self) { muscle in
                let items = exercises.filter { $0.muscle == muscle }.sorted { $0.name < $1.name }
                if !items.isEmpty {
                    Section(muscle.displayName) {
                        ForEach(items) { exercise in
                            Button {
                                toggle(exercise)
                            } label: {
                                HStack {
                                    Text(exercise.name).foregroundStyle(.primary)
                                    Spacer()
                                    if selected.contains(exercise.persistentModelID) {
                                        Image(systemName: "checkmark").foregroundStyle(.tint)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Свободная тренировка")
        .safeAreaInset(edge: .bottom) {
            Button("Начать свободную тренировку") {
                let plan = exercises.filter { selected.contains($0.persistentModelID) }.map { ex in
                    PlannedExercise(sets: 3, repMin: 8, repMax: 12, startWeightKg: 0, day: nil, exercise: ex)
                }
                _ = WorkoutService(context: modelContext).startSession(dayLabel: nil, plan: plan)
            }
            .buttonStyle(.borderedProminent)
            .frame(maxWidth: .infinity)
            .padding()
            .background(.bar)
        }
    }

    private func toggle(_ exercise: Exercise) {
        let id = exercise.persistentModelID
        if selected.contains(id) {
            selected.remove(id)
        } else {
            selected.insert(id)
        }
    }
}
