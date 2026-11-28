import AtletCore
import SwiftData
import SwiftUI
import Charts

/// Вес тела: ввод, тренд, Здоровье (спека §6.5).
struct WeightView: View {

    @Environment(\.modelContext) private var modelContext
    @Query private var measurements: [BodyMeasurement]
    @Query private var profiles: [UserProfile]

    @AppStorage("writeWeightToHealth") private var writeWeightToHealth = false

    @State private var weightText = ""
    @State private var showRecalcBanner = false
    @State private var recalcText = ""

    private var weights: [(date: Date, kg: Double)] {
        measurements.filter { $0.type == .weight }.sorted { $0.date < $1.date }
            .map { (date: $0.date, kg: $0.value) }
    }

    private var delta7: Double? {
        WeightTrend.delta(days: 7, points: weights, calendar: .current, anchor: Date())
    }

    var body: some View {
        List {
            Section("Ввод") {
                HStack {
                    TextField("Вес, кг", text: $weightText).keyboardType(.decimalPad)
                    Button("Записать") { addWeight() }
                        .disabled(Double(weightText.replacingOccurrences(of: ",", with: ".")) == nil)
                }
                Toggle("Отправлять в Apple Здоровье", isOn: $writeWeightToHealth)
                Button("Подтянуть из Здоровья") {
                    Task { await importFromHealth() }
                }
                .disabled(!HealthKitService.shared.isAvailable)
            }
            if let delta = delta7 {
                Section {
                    Text(deltaText(delta)).font(.subheadline).foregroundStyle(.secondary)
                }
            }
            Section("График") {
                chart
                    .frame(height: 180)
            }
            if showRecalcBanner {
                Section {
                    Label(recalcText, systemImage: "arrow.triangle.2.circlepath")
                        .font(.footnote)
                        .foregroundStyle(.green)
                }
            }
            Section("Записи") {
                ForEach(measurements.filter { $0.type == .weight }.sorted { $0.date > $1.date }) { m in
                    LabeledContent(Formatters.weekdayDate.string(from:m.date), value: Formatters.kg(m.value))
                        .swipeActions {
                            Button(role: .destructive) {
                                modelContext.delete(m)
                                try? modelContext.save()
                            } label: { Label("Удалить", systemImage: "trash") }
                        }
                }
            }
        }
        .navigationTitle("Вес")
    }

    private var chart: some View {
        let points = weights
        let trend = WeightTrend.movingAverage(points: points, calendar: .current)
        return Chart {
            ForEach(points, id: \.date) { point in
                LineMark(x: .value("Дата", point.date), y: .value("Кг", point.kg))
                    .foregroundStyle(.secondary)
                    .symbol(.circle)
            }
            ForEach(trend, id: \.date) { point in
                LineMark(x: .value("Дата", point.date), y: .value("Среднее", point.avg))
                    .foregroundStyle(.tint)
            }
        }
        .accessibilityLabel("График веса с трендом")
    }

    private func deltaText(_ delta: Double) -> String {
        let sign = delta >= 0 ? "+" : "−"
        let value = String(format: "%.1f", abs(delta)).replacingOccurrences(of: ".", with: ",")
        return "За 7 дней: \(sign)\(value) кг"
    }

    private func addWeight() {
        guard let kg = Double(weightText.replacingOccurrences(of: ",", with: ".")), kg > 30, kg < 250 else { return }
        modelContext.insert(BodyMeasurement(date: Date(), type: .weight, value: kg, source: .manual))
        try? modelContext.save()
        weightText = ""
        let store = ProfileStore(context: modelContext)
        if store.recalcTargetsIfNeeded(currentWeightKg: kg) {
            recalcText = "Нормы пересчитаны: \(Formatters.kcal(store.profile?.targetKcal ?? 0))"
            showRecalcBanner = true
        }
        if writeWeightToHealth {
            Task { await HealthKitService.shared.saveBodyWeight(kg, at: Date()) }
        }
    }

    /// Импорт веса из Здоровья без дублей: ручные записи за тот же день не дублируются.
    private func importFromHealth() async {
        let fetched = await HealthKitService.shared.readRecentWeight(limit: 100)
        let manualDays = Set(weights.map { Calendar.current.startOfDay(for: $0.date) })
        let existing = Set(weights.map { Calendar.current.startOfDay(for: $0.date) })
        _ = manualDays
        for entry in fetched {
            let day = Calendar.current.startOfDay(for: entry.date)
            guard !existing.contains(day) else { continue }
            modelContext.insert(BodyMeasurement(date: entry.date, type: .weight, value: entry.kg, source: .healthKit))
        }
        try? modelContext.save()
    }
}
