import AtletCore
import SwiftData
import SwiftUI

/// Программа Фулбоди A/B (спека §6.2): статус недели и подсказки весов.
struct ProgramView: View {

    @Environment(\.modelContext) private var modelContext
    @Query private var templates: [ProgramTemplate]

    private var template: ProgramTemplate? {
        templates.first
    }

    private var sortedDays: [ProgramDay] {
        (template?.days ?? []).sorted { $0.order < $1.order }
    }

    var body: some View {
        List {
            if let template {
                Section("Программа") {
                    Text(template.dayDescription).font(.subheadline).foregroundStyle(.secondary)
                }
                ForEach(sortedDays.sorted { $0.order < $1.order }) { day in
                    Section("Тренировка \(day.label)") {
                        ForEach(day.planned.sorted { $0.exercise?.name ?? "" < $1.exercise?.name ?? "" }) { planned in
                            plannedRow(planned)
                        }
                    }
                }
            } else {
                ContentUnavailableView("Программа ещё не создана", systemImage: "dumbbell",
                                       description: Text("Перезапустите приложение — базовая программа создастся автоматически."))
            }
        }
        .navigationTitle("Программа")
    }

    @ViewBuilder
    private func plannedRow(_ planned: PlannedExercise) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(planned.exercise?.name ?? "Упражнение").font(.body)
                Text(setsDescription(planned))
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if let exercise = planned.exercise {
                let store = WorkoutService(context: modelContext)
                Text(Formatters.kg(store.suggestedWeight(exercise: exercise, plan: planned)))
                    .font(.callout.monospacedDigit())
                    .foregroundStyle(.tint)
            }
        }
    }

    private func setsDescription(_ planned: PlannedExercise) -> String {
        if planned.repMin == planned.repMax {
            return "\(planned.sets) x \(planned.repMax) повторов"
        }
        return "\(planned.sets) x \(planned.repMin)-\(planned.repMax) повторов"
    }
}
