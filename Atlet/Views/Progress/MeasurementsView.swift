import AtletCore
import SwiftData
import SwiftUI

/// Замеры: типы, список, ввод (спека §6.5).
struct MeasurementsView: View {

    @Environment(\.modelContext) private var modelContext
    @Query private var measurements: [BodyMeasurement]

    @State private var type: MeasurementType = .chest
    @State private var valueText = ""

    private var forType: [BodyMeasurement] {
        measurements.filter { $0.type == type }.sorted { $0.date > $1.date }
    }

    var body: some View {
        List {
            Section("Тип замера") {
                Picker("Тип", selection: $type) {
                    ForEach(MeasurementType.allCases.filter { $0 != .weight }, id: \.self) {
                        Text($0.displayName).tag($0)
                    }
                }
                .pickerStyle(.segmented)
            }
            Section("Новый замер") {
                HStack {
                    TextField("Значение, см", text: $valueText).keyboardType(.decimalPad)
                    Button("Записать", action: add)
                        .disabled(Double(valueText.replacingOccurrences(of: ",", with: ".")) == nil)
                }
            }
            Section(type.displayName) {
                ForEach(forType, id: \.persistentModelID) { m in
                    LabeledContent(Formatters.dayDate.string(from:m.date), value: String(format: "%.1f см", m.value).replacingOccurrences(of: ".", with: ","))
                        .swipeActions {
                            Button(role: .destructive) {
                                modelContext.delete(m)
                                try? modelContext.save()
                            } label: { Label("Удалить", systemImage: "trash") }
                        }
                }
                if forType.isEmpty {
                    Text("Нет записей").font(.footnote).foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle("Замеры")
    }

    private func add() {
        guard let value = Double(valueText.replacingOccurrences(of: ",", with: ".")), value > 20, value < 250 else { return }
        modelContext.insert(BodyMeasurement(date: Date(), type: type, value: value, source: .manual))
        try? modelContext.save()
        valueText = ""
    }
}
