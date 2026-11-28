import AtletCore
import SwiftData
import SwiftUI
import Charts

/// Экран сна (спека §6.4): ручной лог, график, сравнение, HealthKit-синхронизация.
struct SleepView: View {

    @Environment(\.modelContext) private var modelContext
    @Query private var records: [SleepRecord]
    @Query private var sessions: [WorkoutSession]

    @AppStorage("trainingWeekdays") private var trainingWeekdays = "2,4,6"
    @State private var showLog = false
    @State private var period: Period = .week

    enum Period: String, CaseIterable { case week = "7 дней", month = "30 дней" }

    var body: some View {
        List {
            Section {
                Button("Записать сон") { showLog = true }
            }
            Section("Длительность сна") {
                Picker("Период", selection: $period) {
                    ForEach(Period.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                chart
                weeklyAverageRow
            }
            Section("Связь с тренировками") {
                comparisonRow
            }
            Section("Последние записи") {
                ForEach(sorted.prefix(10), id: \.persistentModelID) { record in
                    HStack {
                        Text(Formatters.dayDate.string(from:record.nightDate))
                        Spacer()
                        Text(String(format: "%.1f ч", record.durationHours).replacingOccurrences(of: ".", with: ","))
                        Image(systemName: record.source == .healthKit ? "heart.text.square" : "hand.tap")
                            .foregroundStyle(.secondary)
                            .font(.caption)
                    }
                }
            }
        }
        .navigationTitle("Сон")
        .sheet(isPresented: $showLog) {
            SleepLogSheet()
        }
        .task {
            await syncFromHealth()
        }
    }

    private var sorted: [SleepRecord] {
        records.sorted { $0.nightDate > $1.nightDate }
    }

    private var periodRecords: [SleepPoint] {
        let days = period == .week ? 7 : 30
        let since = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        return sorted.filter { $0.nightDate >= since }
            .map { SleepPoint(nightDate: $0.nightDate, hours: $0.durationHours, source: $0.source) }
    }

    private var chart: some View {
        Chart(periodRecords, id: \.nightDate) { point in
            BarMark(
                x: .value("Ночь", point.nightDate, unit: .day),
                y: .value("Часы", point.hours),
                width: .fixed(12)
            )
            .foregroundStyle(point.source == .healthKit ? Color.blue : Color.accentColor)
        }
        .frame(height: 160)
        .accessibilityLabel("График длительности сна за \(period.rawValue)")
    }

    private var weeklyAverageRow: some View {
        let points = periodRecords
        let avg = SleepStats.weeklyAverage(records: points, calendar: .current, anchor: Date())
        return LabeledContent(
            "Среднее за \(period.rawValue)",
            value: avg.map { String(format: "%.1f ч", $0).replacingOccurrences(of: ".", with: ",") } ?? "—"
        )
    }

    private var comparisonRow: some View {
        let weekdays = Set(trainingWeekdays.split(separator: ",").compactMap { Int($0) })
        let trainingDates = sessions.filter { $0.isFinished }.map(\.startedAt)
        let points = sorted.map { SleepPoint(nightDate: $0.nightDate, hours: $0.durationHours, source: $0.source) }
        let text = SleepStats.comparison(records: points, trainingDates: trainingDates, calendar: .current)
        return Text(text ?? "Нужно минимум по две ночи перед тренировками и перед отдыхом.")
            .font(.subheadline)
            .foregroundStyle(text == nil ? .secondary : .primary)
    }

    /// Догружаем ночные записи из HealthKit: за существующую nightDate дубль не создаём.
    private func syncFromHealth() async {
        guard HealthKitService.shared.isAvailable else { return }
        let fetched = await HealthKitService.shared.readSleepLast(days: 30)
        let existing = Set(sorted.map { Calendar.current.startOfDay(for: $0.nightDate) })
        for entry in fetched {
            guard let wake = entry.wake else { continue }
            let night = DurationMath.nightDate(for: wake, calendar: .current)
            guard !existing.contains(night) else { continue }
            modelContext.insert(SleepRecord(
                nightDate: night, bedTime: entry.bedTime, wakeTime: wake,
                durationHours: entry.hours, source: .healthKit, quality: nil
            ))
        }
        try? modelContext.save()
    }
}
