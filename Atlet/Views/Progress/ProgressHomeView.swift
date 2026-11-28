import AtletCore
import SwiftData
import SwiftUI
import Charts

/// Вкладка «Прогресс» (спека §6.5).
struct ProgressHomeView: View {

    @Environment(\.modelContext) private var modelContext
    @Query private var sessions: [WorkoutSession]

    var body: some View {
        NavigationStack {
            List {
                Section("Обзор") {
                    NavigationLink("Вес и тренд", destination: WeightView())
                    NavigationLink("Замеры", destination: MeasurementsView())
                    NavigationLink("Рекорды", destination: RecordsView())
                }
                Section("Тренировочный объём по неделям") {
                    volumeChart.frame(height: 160)
                }
                Section {
                    LabeledContent("Серия недель", value: "\(VolumeStats.streakWeeks(sessionDates: sessions.filter(\.isFinished).map(\.startedAt), calendar: .current))")
                }
            }
            .navigationTitle("Прогресс")
        }
    }

    private var volumeChart: some View {
        let points = VolumeStats.weeklyVolume(
            sessions: sessions.filter(\.isFinished).map { (date: $0.startedAt, volumeKg: $0.totalVolumeKg) },
            calendar: .current
        )
        return Chart(points, id: \.weekStart) { point in
            BarMark(
                x: .value("Неделя", point.weekStart, unit: .weekOfYear),
                y: .value("Объём, кг", point.volumeKg)
            )
        }
        .accessibilityLabel("График недельного тренировочного объёма")
    }
}
