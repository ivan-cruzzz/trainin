import SwiftData
import SwiftUI

/// История завершённых тренировок (спека §6.2).
struct WorkoutHistoryView: View {

    @Query private var sessions: [WorkoutSession]

    private var finished: [WorkoutSession] {
        sessions.filter(\.isFinished).sorted { $0.startedAt > $1.startedAt }
    }

    var body: some View {
        List {
            ForEach(finished) { session in
                NavigationLink {
                    WorkoutDetailView(session: session)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(Formatters.dayDate.string(from:session.startedAt) + (session.dayLabel.map { " — тренировка \($0)" } ?? ""))
                            .font(.body)
                        Text("\(Formatters.kg(session.totalVolumeKg)) · \(Formatters.duration(session.finishedAt.map { $0.timeIntervalSince(session.startedAt) } ?? 0))")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .overlay {
            if finished.isEmpty {
                ContentUnavailableView("Пока нет тренировок", systemImage: "calendar.badge.clock",
                                       description: Text("Завершённые тренировки появятся здесь."))
            }
        }
        .navigationTitle("История")
    }
}

/// Полная сессия: подходы по упражнениям (спека §6.2).
struct WorkoutDetailView: View {

    let session: WorkoutSession

    private var grouped: [(exercise: String, sets: [SetEntry])] {
        Dictionary(grouping: session.sets.sorted { $0.index < $1.index }) {
            $0.exercise?.name ?? "Упражнение"
        }
        .map { (exercise: $0.key, sets: $0.value) }
        .sorted { $0.exercise < $1.exercise }
    }

    var body: some View {
        List {
            Section("Итоги") {
                LabeledContent("Дата", value: Formatters.weekdayDate.string(from:session.startedAt))
                LabeledContent("Объём", value: Formatters.kg(session.totalVolumeKg))
                LabeledContent("Длительность", value: Formatters.duration(session.finishedAt.map { $0.timeIntervalSince(session.startedAt) } ?? 0))
            }
            ForEach(grouped, id: \.exercise) { group in
                Section(group.exercise) {
                    ForEach(group.sets, id: \.persistentModelID) { set in
                        Text("Подход \(set.index + 1): \(Formatters.kg(set.weightKg)) x \(set.reps)\(set.isCompleted ? "" : " (не выполнен)")")
                            .font(.callout)
                    }
                }
            }
        }
        .navigationTitle("Тренировка \(session.dayLabel ?? "")")
    }
}
