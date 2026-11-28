import AtletCore
import SwiftData
import SwiftUI

/// Ручной лог сна: лёг/встал + качество 1-5 (спека §6.4).
struct SleepLogSheet: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var bedTime = Calendar.current.date(byAdding: .hour, value: -8, to: Date()) ?? Date()
    @State private var wakeTime = Date()
    @State private var quality = 3

    private var hours: Double { DurationMath.sleepHours(bedTime: bedTime, wakeTime: wakeTime) }

    var body: some View {
        NavigationStack {
            Form {
                Section("Время") {
                    DatePicker("Лёг спать", selection: $bedTime)
                    DatePicker("Проснулся", selection: $wakeTime)
                    LabeledContent("Длительность", value: String(format: "%.1f ч", hours).replacingOccurrences(of: ".", with: ","))
                }
                Section("Качество") {
                    Picker("Качество сна", selection: $quality) {
                        Text("😴").tag(1)
                        Text("😕").tag(2)
                        Text("😐").tag(3)
                        Text("🙂").tag(4)
                        Text("😄").tag(5)
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Сон")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        modelContext.insert(SleepRecord(
                            nightDate: DurationMath.nightDate(for: wakeTime, calendar: .current),
                            bedTime: bedTime, wakeTime: wakeTime,
                            durationHours: hours, source: .manual, quality: quality
                        ))
                        try? modelContext.save()
                        dismiss()
                    }
                }
            }
        }
    }
}
