import SwiftData
import SwiftUI

/// Вкладка «Тренировки»: программа, история, рекорды, библиотека.
struct WorkoutsTabView: View {

    @Environment(\.modelContext) private var modelContext
    @Query private var sessions: [WorkoutSession]

    private var activeSession: WorkoutSession? {
        sessions.filter { !$0.isFinished }.max { $0.startedAt < $1.startedAt }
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
            .safeAreaInset(edge: .bottom) {
                if let session = activeSession {
                    NavigationLink {
                        ActiveWorkoutView(session: session)
                    } label: {
                        Label("Продолжить тренировку от \(Formatters.time.string(from:session.startedAt))",
                              systemImage: "figure.run")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .padding()
                }
            }
        }
        .onAppear {
            ContentSeeder.seedIfNeeded(context: modelContext)
        }
    }
}
