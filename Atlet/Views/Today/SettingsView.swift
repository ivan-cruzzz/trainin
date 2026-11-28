import AtletCore
import SwiftData
import UniformTypeIdentifiers
import SwiftUI

/// Настройки (спека §6.6): профиль, цели, тренировки, HealthKit, данные.
struct SettingsView: View {

    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    private var profile: UserProfile? { profiles.first }

    @AppStorage("trainingWeekdays") private var trainingWeekdays = "2,4,6"
    @AppStorage("firstLabel") private var firstLabel = "A"
    @AppStorage("restUpperSec") private var restUpperSec = 90
    @AppStorage("restLowerSec") private var restLowerSec = 150
    @AppStorage("writeWeightToHealth") private var writeWeightToHealth = false

    @State private var manualKcal = ""
    @State private var manualProtein = ""
    @State private var manualFat = ""
    @State private var manualCarbs = ""
    @State private var exportURL: URL?
    @State private var showImport = false
    @State private var confirmDeleteAll = false
    @State private var importMessage: String?
    @State private var healthStatus = ""

    private let weekdayLabels: [(number: Int, title: String)] = [
        (2, "Пн"), (3, "Вт"), (4, "Ср"), (5, "Чт"), (6, "Пт"), (7, "Сб"), (1, "Вс"),
    ]

    var body: some View {
        Form {
            Section("Профиль") {
                NavigationLink("Данные профиля", destination: ProfileEditView())
                if let profile {
                    LabeledContent("Норма", value: Formatters.kcal(profile.targetKcal))
                    LabeledContent("Белки / жиры / углеводы", value: "\(Int(profile.targetProteinG)) / \(Int(profile.targetFatG)) / \(Int(profile.targetCarbG)) г")
                }
            }
            goalsSection
            workoutsSection
            healthSection
            dataSection
        }
        .navigationTitle("Настройки")
        .sheet(item: $exportURL) { url in
            ShareLink(item: url, message: Text("Резервная копия «Атлета»"))
        }
        .fileImporter(isPresented: $showImport, allowedContentTypes: [.json]) { result in
            handleImport(result)
        }
        .confirmationDialog("Удалить все данные?", isPresented: $confirmDeleteAll, titleVisibility: .visible) {
            Button("Удалить всё", role: .destructive, action: deleteAll)
            Button("Отмена", role: .cancel) {}
        } message: {
            Text("Профиль, тренировки, питание, сон и замеры будут удалены безвозвратно.")
        }
        .alert("Импорт", isPresented: Binding(
            get: { importMessage != nil },
            set: { if !$0 { importMessage = nil } }
        )) {
            Button("ОК", role: .cancel) {}
        } message: {
            Text(importMessage ?? "")
        }
    }

    private var goalsSection: some View {
        Section("Цели КБЖУ") {
            if let profile {
                Button("Пересчитать автоматически (авто, +300 ккал)") {
                    let store = ProfileStore(context: modelContext)
                    store.setGoalMode(.auto)
                    var descriptor = FetchDescriptor<BodyMeasurement>()
                    descriptor.predicate = #Predicate { $0.type == MeasurementType.weight }
                    descriptor.sortBy = [SortDescriptor(\.date, order: .reverse)]
                    let latestWeight = (try? modelContext.fetch(descriptor))?.first?.value
                        ?? profile.lastRecalcWeightKg
                    store.forceRecalc(currentWeightKg: latestWeight)
                }
                TextField("Ккал", text: $manualKcal).keyboardType(.numberPad)
                TextField("Белки, г", text: $manualProtein).keyboardType(.numberPad)
                TextField("Жиры, г", text: $manualFat).keyboardType(.numberPad)
                TextField("Углеводы, г", text: $manualCarbs).keyboardType(.numberPad)
                Button("Задать вручную") {
                    let store = ProfileStore(context: modelContext)
                    store.setManualTargets(
                        kcal: Double(manualKcal) ?? profile.targetKcal,
                        protein: Double(manualProtein) ?? profile.targetProteinG,
                        fat: Double(manualFat) ?? profile.targetFatG,
                        carbs: Double(manualCarbs) ?? profile.targetCarbG
                    )
                    store.setGoalMode(.manual)
                    importMessage = "Нормы заданы вручную."
                }
            } else {
                Text("Сначала заполните профиль.").foregroundStyle(.secondary)
            }
        }
    }

    private var workoutsSection: some View {
        Section("Тренировки") {
            HStack {
                ForEach(weekdayLabels, id: \.number) { day in
                    Toggle(day.title, isOn: weekdayBinding(day.number))
                        .toggleStyle(.button)
                        .labelsHidden()
                }
            }
            Picker("Первая тренировка недели", selection: $firstLabel) {
                Text("A").tag("A")
                Text("B").tag("B")
            }
            .pickerStyle(.segmented)
            Stepper("Отдых, верх тела: \(restUpperSec) с", value: $restUpperSec, in: 30...300, step: 15)
            Stepper("Отдых, ноги: \(restLowerSec) с", value: $restLowerSec, in: 60...300, step: 15)
        }
    }

    private var healthSection: some View {
        Section("Apple Здоровье") {
            Text(healthStatus.isEmpty ? (HealthKitService.shared.isAvailable ? "Доступно" : "Недоступно на этом устройстве") : healthStatus)
                .foregroundStyle(.secondary)
            Button("Запросить доступ") {
                Task {
                    let ok = await HealthKitService.shared.requestAuthorization()
                    healthStatus = ok ? "Разрешения выданы" : "Доступ не выдан"
                }
            }
            Toggle("Записывать вес в Здоровье", isOn: $writeWeightToHealth)
        }
    }

    private var dataSection: some View {
        Section("Данные") {
            Button("Экспорт резервной копии", action: exportBackup)
                .disabled(profile == nil)
            Button("Импорт из файла") { showImport = true }
            Button("Удалить все данные", role: .destructive) { confirmDeleteAll = true }
        }
    }

    private func weekdayBinding(_ number: Int) -> Binding<Bool> {
        Binding(
            get: {
                trainingWeekdays.split(separator: ",").compactMap { Int($0) }.contains(number)
            },
            set: { on in
                var days = Set(trainingWeekdays.split(separator: ",").compactMap { Int($0) })
                if on { days.insert(number) } else { days.remove(number) }
                let order = [2, 3, 4, 5, 6, 7, 1]
                trainingWeekdays = order.filter { days.contains($0) }.map(String.init).joined(separator: ",")
            }
        )
    }

    private func exportBackup() {
        do {
            let data = try BackupService.exportData(context: modelContext)
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("atlet-backup.json")
            try data.write(to: url)
            exportURL = url
        } catch {
            importMessage = "Не удалось экспортировать: \(error.localizedDescription)"
        }
    }

    private func handleImport(_ result: Result<URL, Error>) {
        switch result {
        case .failure(let error):
            importMessage = "Файл не выбран: \(error.localizedDescription)"
        case .success(let url):
            do {
                let secured = url.startAccessingSecurityScopedResource()
                defer { if secured { url.stopAccessingSecurityScopedResource() } }
                let data = try Data(contentsOf: url)
                try BackupService.importData(data, into: modelContext)
                importMessage = "Данные восстановлены."
            } catch {
                importMessage = "Импорт не выполнен: файл повреждён или не подходит."
            }
        }
    }

    private func deleteAll() {
        let types = AppModelContainer.models
        for type in types {
            try? modelContext.delete(model: type)
        }
        try? modelContext.save()
        importMessage = "Все данные удалены."
    }
}

extension URL: @retroactive Identifiable {
    public var id: String { absoluteString }
}
