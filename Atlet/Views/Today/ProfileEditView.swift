import AtletCore
import SwiftData
import SwiftUI

/// Правка профиля: пересчёт норм в режиме «авто» (спека §6.6).
struct ProfileEditView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query private var profiles: [UserProfile]
    private var profile: UserProfile? { profiles.first }

    @State private var heightText = ""
    @State private var activityLevel = 2
    @State private var workoutsPerWeek = 3
    @State private var loaded = false

    var body: some View {
        Form {
            if let profile {
                Section("Данные") {
                    TextField("Рост, см", text: $heightText)
                        .keyboardType(.decimalPad)
                    Picker("Активность", selection: $activityLevel) {
                        Text("Минимальная").tag(0)
                        Text("Лёгкая").tag(1)
                        Text("Средняя").tag(2)
                        Text("Высокая").tag(3)
                        Text("Очень высокая").tag(4)
                    }
                    Stepper("Тренировок в неделю: \(workoutsPerWeek)", value: $workoutsPerWeek, in: 1...7)
                }
                Section {
                    Button("Пересчитать нормы по текущим данным") {
                        saveChanges(profile: profile)
                    }
                    .disabled(heightText.isEmpty)
                } footer: {
                    Text("Нормы пересчитываются автоматически при изменении веса на 2 кг и более.")
                }
            }
        }
        .navigationTitle("Профиль")
        .onAppear(perform: loadProfile)
    }

    private func loadProfile() {
        guard let profile, !loaded else { return }
        heightText = String(Int(profile.heightCm))
        activityLevel = profile.activityLevel
        workoutsPerWeek = profile.workoutsPerWeek
        loaded = true
    }

    private func saveChanges(profile: UserProfile) {
        if let h = Double(heightText.replacingOccurrences(of: ",", with: ".")), h > 100 {
            profile.heightCm = h
        }
        profile.activityLevel = activityLevel
        profile.workoutsPerWeek = workoutsPerWeek
        try? modelContext.save()

        // Спека §6.6: правка профиля пересчитывает нормы в режиме «авто».
        var descriptor = FetchDescriptor<BodyMeasurement>()
        descriptor.predicate = #Predicate { $0.type == MeasurementType.weight }
        descriptor.sortBy = [SortDescriptor(\.date, order: .reverse)]
        let latestWeight = (try? modelContext.fetch(descriptor))?.first?.value
        let store = ProfileStore(context: modelContext)
        store.forceRecalc(currentWeightKg: latestWeight ?? profile.lastRecalcWeightKg)
        dismiss()
    }
}
