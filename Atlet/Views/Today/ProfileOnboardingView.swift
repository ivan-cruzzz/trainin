import AtletCore
import SwiftData
import SwiftUI

/// Онбординг-профиль при первом запуске (спека §6.3).
struct ProfileOnboardingView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var isMale = true
    @State private var birthDate = Calendar.current.date(from: DateComponents(year: 1998, month: 1, day: 1))!
    @State private var heightText = "175"
    @State private var weightText = "70"
    @State private var activityLevel = 2
    @State private var workoutsPerWeek = 3

    private var isValid: Bool {
        Double(heightText.replacingOccurrences(of: ",", with: ".")) ?? 0 > 100
            && Double(weightText.replacingOccurrences(of: ",", with: ".")) ?? 0 > 30
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Пол") {
                    Picker("Пол", selection: $isMale) {
                        Text("Мужской").tag(true)
                        Text("Женский").tag(false)
                    }
                    .pickerStyle(.segmented)
                }
                Section("Данные") {
                    DatePicker("Дата рождения", selection: $birthDate, displayedComponents: .date)
                    TextField("Рост, см", text: $heightText)
                        .keyboardType(.decimalPad)
                    TextField("Текущий вес, кг", text: $weightText)
                        .keyboardType(.decimalPad)
                }
                Section("Активность вне зала") {
                    Picker("Активность", selection: $activityLevel) {
                        Text("Минимальная").tag(0)
                        Text("Лёгкая").tag(1)
                        Text("Средняя").tag(2)
                        Text("Высокая").tag(3)
                        Text("Очень высокая").tag(4)
                    }
                }
                Section("Зал") {
                    Stepper("Тренировок в неделю: \(workoutsPerWeek)", value: $workoutsPerWeek, in: 1...7)
                }
                Section {
                    Text("Рассчитаем норму калорий и БЖУ с профицитом +300 ккал для набора массы.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Добро пожаловать")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Начать") {
                        let store = ProfileStore(context: modelContext)
                        store.completeOnboarding(
                            isMale: isMale, birthDate: birthDate,
                            heightCm: Double(heightText.replacingOccurrences(of: ",", with: ".")) ?? 175,
                            weightKg: Double(weightText.replacingOccurrences(of: ",", with: ".")) ?? 70,
                            activityLevel: activityLevel, workoutsPerWeek: workoutsPerWeek
                        )
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}
