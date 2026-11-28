import AtletCore
import SwiftData
import SwiftUI

/// Библиотека упражнений (спека §6.2): группы мышц, поиск, создание своего.
struct ExerciseLibraryView: View {

    @Environment(\.modelContext) private var modelContext
    @Query private var exercises: [Exercise]
    @State private var searchText = ""
    @State private var showCreate = false

    private var filtered: [Exercise] {
        let list = searchText.isEmpty ? exercises : exercises.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        return list.sorted { $0.name < $1.name }
    }

    var body: some View {
        List {
            ForEach(MuscleGroup.allCases, id: \.self) { muscle in
                let items = filtered.filter { $0.muscle == muscle }
                if !items.isEmpty {
                    Section(muscle.displayName) {
                        ForEach(items) { exercise in
                            VStack(alignment: .leading, spacing: 2) {
                                HStack {
                                    Text(exercise.name)
                                    if !exercise.isBuiltIn {
                                        Text("своё").font(.caption2).foregroundStyle(.tint)
                                    }
                                }
                                Text(exercise.equipment.displayName)
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .searchable(text: $searchText, prompt: "Поиск упражнения")
        .navigationTitle("Упражнения")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showCreate = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Новое упражнение")
            }
        }
        .sheet(isPresented: $showCreate) {
            CreateExerciseSheet()
        }
    }
}

/// Создание своего упражнения (спека §6.2).
struct CreateExerciseSheet: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var muscle: MuscleGroup = .chest
    @State private var equipment: EquipmentType = .barbell
    @State private var stepText = "2.5"

    var body: some View {
        NavigationStack {
            Form {
                TextField("Название", text: $name)
                Picker("Группа мышц", selection: $muscle) {
                    ForEach(MuscleGroup.allCases, id: \.self) { Text($0.displayName).tag($0) }
                }
                Picker("Снаряд", selection: $equipment) {
                    ForEach(EquipmentType.allCases, id: \.self) { Text($0.displayName).tag($0) }
                }
                TextField("Шаг прогрессии, кг", text: $stepText).keyboardType(.decimalPad)
            }
            .navigationTitle("Новое упражнение")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Добавить") {
                        let step = Double(stepText.replacingOccurrences(of: ",", with: ".")) ?? 2.5
                        modelContext.insert(Exercise(name: name, muscle: muscle, equipment: equipment,
                                                techniqueHint: "", progressionStepKg: step, isBuiltIn: false))
                        try? modelContext.save()
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
