import SwiftData
import SwiftUI

/// Личные рекорды: лучший подход и оценка 1ПМ (спека §6.2/§6.5).
struct RecordsView: View {

    @Environment(\.modelContext) private var modelContext
    @Query private var exercises: [Exercise]

    var body: some View {
        let store = WorkoutService(context: modelContext)
        let withRecords = exercises
            .map { (exercise: $0, record: store.bestSet(exercise: $0)) }
            .filter { $0.record != nil }
            .sorted { $0.exercise.name < $1.exercise.name }

        List {
            ForEach(withRecords, id: \.exercise.persistentModelID) { item in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.exercise.name).font(.body)
                        Text(Formatters.dayDate.string(from:item.record!.date))
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(Formatters.kg(item.record!.weight)) x \(item.record!.reps)").font(.callout.monospacedDigit())
                        Text("1ПМ ≈ \(Formatters.kg(store.estimated1RM(exercise: item.exercise)))")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .overlay {
            if withRecords.isEmpty {
                ContentUnavailableView("Рекордов пока нет", systemImage: "trophy",
                                       description: Text("Лучшие подходы появятся после первых тренировок."))
            }
        }
        .navigationTitle("Рекорды")
    }
}
