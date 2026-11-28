import SwiftData
import SwiftUI

/// Создание своего продукта: КБЖУ на 100 г или на штуку (спека §6.3).
struct CreateFoodView: View {

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var kcal = ""
    @State private var protein = ""
    @State private var fat = ""
    @State private var carbs = ""
    @State private var isPiece = false

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty && (Double(kcal) ?? 0) > 0
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Название", text: $name)
                Toggle("На 1 штуку (а не на 100 г)", isOn: $isPiece)
                Section("КБЖУ \(isPiece ? "на 1 шт" : "на 100 г")") {
                    TextField("Ккал", text: $kcal).keyboardType(.decimalPad)
                    TextField("Белки, г", text: $protein).keyboardType(.decimalPad)
                    TextField("Жиры, г", text: $fat).keyboardType(.decimalPad)
                    TextField("Углеводы, г", text: $carbs).keyboardType(.decimalPad)
                }
            }
            .navigationTitle("Новый продукт")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Добавить") {
                        modelContext.insert(FoodItem(
                            name: name.trimmingCharacters(in: .whitespaces),
                            kcal100: Double(kcal.replacingOccurrences(of: ",", with: ".")) ?? 0,
                            protein100: Double(protein.replacingOccurrences(of: ",", with: ".")) ?? 0,
                            fat100: Double(fat.replacingOccurrences(of: ",", with: ".")) ?? 0,
                            carb100: Double(carbs.replacingOccurrences(of: ",", with: ".")) ?? 0,
                            isPiece: isPiece, isBuiltIn: false, isFavorite: false
                        ))
                        try? modelContext.save()
                        dismiss()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
}
