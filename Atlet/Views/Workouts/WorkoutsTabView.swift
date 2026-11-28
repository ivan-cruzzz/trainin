import SwiftData
import SwiftUI

/// Вкладка «Тренировки»: программа, история, рекорды, библиотека.
struct WorkoutsTabView: View {

    @Environment(\.modelContext) private var modelContext
    @Query private var sessions: [WorkoutSession]

    private var hasActiveSession: Bool {
        sessions.contains { !$0.isFinished }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Тренировка") {
                    NavigationLink("Программа A/B", destination: ProgramView())
                    NavigationLink("Свободная тренировка", destination: FreeWorkoutPickerView())
                }
                Section("Отчёты") {
                    NavigationLink("История", destination: WorkoutHistoryView())
                    NavigationLink("Рекорды", destination: RecordsView())
                    NavigationLink("Упражнения", destination: ExerciseLibraryView())
                }
            }
            .navigationTitle("Тренировки")
            .toolbar {
                if hasActiveSession {
                    ToolbarItem(placement: .topBarTrailing) {
                        Text("Тренировка идёт").font(.caption).foregroundStyle(.tint)
                    }
                }
            }
        }
        .onAppear {
            ContentSeeder.seedIfNeeded(context: modelContext)
        }
    }
}
