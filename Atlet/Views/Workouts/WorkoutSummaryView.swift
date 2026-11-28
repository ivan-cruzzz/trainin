import SwiftData
import SwiftUI

/// Сводка после тренировки (спека §6.2): длительность, объём, подходы.
struct WorkoutSummaryView: View {

    let session: WorkoutSession
    let onSave: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "figure.strengthtraining.traditional")
                    .font(.system(size: 56))
                    .foregroundStyle(.tint)
                Text("Тренировка завершена")
                    .font(.title2.weight(.semibold))
                HStack(spacing: 24) {
                    summary("Время", Formatters.duration(elapsed))
                    summary("Объём", Formatters.kg(session.totalVolumeKg))
                    summary("Подходы", "\(completedSets)/\(session.sets.count)")
                }
                .padding(.top, 8)
                Spacer()
            }
            .padding()
            .navigationTitle("Итоги")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Продолжить") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        onSave()
                        dismiss()
                    }
                }
            }
        }
    }

    private var elapsed: TimeInterval {
        session.finishedAt.map { $0.timeIntervalSince(session.startedAt) } ?? Date().timeIntervalSince(session.startedAt)
    }

    private var completedSets: Int {
        session.sets.filter(\.isCompleted).count
    }

    private func summary(_ title: String, _ value: String) -> some View {
        VStack(spacing: 4) {
            Text(value).font(.title3.weight(.semibold).monospacedDigit())
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
    }
}
