import AtletCore
import SwiftData
import SwiftUI

/// Режим тренировки (ключевой экран, спека §6.2): подходы, таймер отдыха, прогрессия.
struct ActiveWorkoutView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let session: WorkoutSession

    @Query private var plannedExercises: [PlannedExercise]
    @AppStorage("restUpperSec") private var restUpperSec = 90
    @AppStorage("restLowerSec") private var restLowerSec = 150

    @State private var restSeconds: Int?
    @State private var showSummary = false
    @State private var confirmExit = false

    private var service: WorkoutService { WorkoutService(context: modelContext) }

    private var exerciseGroups: [(exercise: Exercise, sets: [SetEntry])] {
        let sorted = session.sets.sorted { $0.index < $1.index }
        var order: [Exercise] = []
        var grouped: [PersistentIdentifier: [SetEntry]] = [:]
        for set in sorted {
            guard let exercise = set.exercise else { continue }
            if grouped[exercise.persistentModelID] == nil { order.append(exercise) }
            grouped[exercise.persistentModelID, default: []].append(set)
        }
        return order.map { (exercise: $0, sets: grouped[$0.persistentModelID] ?? []) }
    }

    private var elapsed: TimeInterval {
        session.finishedAt.map { $0.timeIntervalSince(session.startedAt) } ?? Date().timeIntervalSince(session.startedAt)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            if let seconds = restSeconds {
                RestTimerView(initialSeconds: seconds) { restSeconds = nil }
                    .id(seconds)
                    .padding([.horizontal, .top], 8)
            }
            List {
                ForEach(exerciseGroups, id: \.exercise.persistentModelID) { group in
                    Section {
                        ForEach(group.sets, id: \.persistentModelID) { set in
                            setRow(set)
                        }
                        if group.sets.allSatisfy(\.isCompleted) {
                            progressionBanner(group)
                        }
                    } header: {
                        Text(group.exercise.name)
                    } footer: {
                        if !group.exercise.techniqueHint.isEmpty {
                            Text(group.exercise.techniqueHint).font(.caption2)
                        }
                    }
                }
            }
        }
        .navigationTitle("Тренировка \(session.dayLabel ?? "")")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Завершить") { showSummary = true }
            }
            ToolbarItem(placement: .cancellationAction) {
                Button("Выйти") { confirmExit = true }
            }
        }
        .interactiveDismissDisabled(!session.isFinished)
        .confirmationDialog("Тренировка идёт. Выйти без сохранения?", isPresented: $confirmExit, titleVisibility: .visible) {
            Button("Выйти без сохранения", role: .destructive) {
                for set in session.sets { modelContext.delete(set) }
                modelContext.delete(session)
                try? modelContext.save()
                dismiss()
            }
            Button("Продолжить", role: .cancel) {}
        }
        .sheet(isPresented: $showSummary) {
            WorkoutSummaryView(session: session) {
                service.finish(session)
                Task { await HealthKitService.shared.saveWorkout(start: session.startedAt, end: Date()) }
                dismiss()
            }
        }
        .onAppear { applySuggestedWeightsIfNeeded() }
    }

    private var header: some View {
        TimelineView(.periodic(from: .now, by: 30)) { _ in
            HStack {
                Label(Formatters.duration(elapsed), systemImage: "clock")
                    .font(.headline.monospacedDigit())
                Spacer()
                Text("Объём: \(Formatters.kg(session.totalVolumeKg))")
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
        }
    }

    @ViewBuilder
    private func setRow(_ set: SetEntry) -> some View {
        HStack(spacing: 10) {
            Button {
                toggleCompleted(set)
            } label: {
                Image(systemName: set.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title)
                    .foregroundStyle(set.isCompleted ? .green : .secondary)
            }
            .frame(width: 48, height: 48)
            .accessibilityLabel(set.isCompleted ? "Подход выполнен" : "Отметить подход")
            Text("№\(set.index + 1)")
                .font(.subheadline)
                .frame(width: 34, alignment: .leading)
            weightField(set)
            repsField(set)
        }
        .padding(.vertical, 2)
    }

    private func weightField(_ set: SetEntry) -> some View {
        HStack(spacing: 4) {
            Button("−") { set.weightKg = max(set.weightKg - 2.5, 0) }
                .font(.title3)
            TextField("кг", text: Binding(
                get: { set.weightKg == set.weightKg.rounded() ? String(Int(set.weightKg)) : String(format: "%.1f", set.weightKg) },
                set: { set.weightKg = Double($0.replacingOccurrences(of: ",", with: ".")) ?? set.weightKg }
            ))
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.center)
            .frame(width: 56)
            Button("+") { set.weightKg += 2.5 }
                .font(.title3)
        }
    }

    private func repsField(_ set: SetEntry) -> some View {
        HStack(spacing: 4) {
            Button("−") { set.reps = max(set.reps - 1, 0) }
                .font(.title3)
            TextField("повт", text: Binding(
                get: { String(set.reps) },
                set: { set.reps = Int($0) ?? set.reps }
            ))
            .keyboardType(.numberPad)
            .multilineTextAlignment(.center)
            .frame(width: 44)
            Button("+") { set.reps += 1 }
                .font(.title3)
        }
    }

    private func toggleCompleted(_ set: SetEntry) {
        set.isCompleted.toggle()
        try? modelContext.save()
        if set.isCompleted {
            let isLegs = set.exercise?.muscle == .legs
            restSeconds = isLegs ? restLowerSec : restUpperSec
        }
    }

    @ViewBuilder
    private func progressionBanner(_ group: (exercise: Exercise, sets: [SetEntry])) -> some View {
        let repMax = targetRepMax(for: group.exercise)
        let allTop = group.sets.allSatisfy { $0.reps >= repMax }
        let recent: [Bool] = [allTop]
        let current = group.sets.last?.weightKg ?? 0
        let decision = ProgressionService.nextWeight(
            currentWeightKg: current, startWeightKg: current, stepKg: group.exercise.progressionStepKg,
            repMax: repMax, recentSessions: recent
        )
        HStack(spacing: 8) {
            Image(systemName: decision.action == .increase ? "arrow.up.circle.fill" : "equal.circle.fill")
                .foregroundStyle(decision.action == .increase ? .green : .secondary)
            Text(bannerText(decision: decision, repMax: repMax, stepKg: group.exercise.progressionStepKg))
                .font(.footnote)
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background((decision.action == .increase ? Color.green.opacity(0.12) : Color(.tertiarySystemGroupedBackground)))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func bannerText(decision: ProgressionDecision, repMax: Int, stepKg: Double) -> String {
        switch decision.action {
        case .increase:
            return "Все подходы по \(repMax)! Далее: \(Formatters.kg(decision.newWeightKg)), шаг +\(stepKg) кг"
        case .deload:
            return "Разгрузка: далее \(Formatters.kg(decision.newWeightKg))"
        case .repeatWeight:
            return "Не добрали — этот же вес на следующей тренировке."
        case .useStart:
            return "Начнём с \(Formatters.kg(decision.newWeightKg))."
        }
    }

    private func targetRepMax(for exercise: Exercise) -> Int {
        for planned in plannedExercises where planned.exercise?.persistentModelID == exercise.persistentModelID {
            return planned.repMax
        }
        return 12
    }

    /// Подставляем подсказанные веса в невыполненные подходы при открытии экрана.
    private func applySuggestedWeightsIfNeeded() {
        guard !session.isFinished else { return }
        var changed = false
        for planned in plannedExercises {
            guard let exercise = planned.exercise else { continue }
            let suggested = service.suggestedWeight(exercise: exercise, plan: planned)
            for set in session.sets where set.exercise?.persistentModelID == exercise.persistentModelID && !set.isCompleted {
                if set.weightKg != suggested {
                    set.weightKg = suggested
                    changed = true
                }
            }
        }
        if changed { try? modelContext.save() }
    }
}
