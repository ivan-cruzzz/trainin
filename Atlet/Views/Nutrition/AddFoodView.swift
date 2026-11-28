import AtletCore
import SwiftData
import SwiftUI

/// Поиск продукта, избранное, недавние, выбор порции (спека §6.3).
struct AddFoodView: View {

    let dayStart: Date

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var foods: [FoodItem]

    @State private var searchText = ""
    @State private var selectedFood: FoodItem?
    @State private var showCreate = false

    private var recentNames: [String] {
        UserDefaults.standard.string(forKey: "recentFoods")?
            .split(separator: "\n").map(String.init) ?? []
    }

    private func markRecent(_ name: String) {
        var list = recentNames.filter { $0 != name }
        list.insert(name, at: 0)
        UserDefaults.standard.set(Array(list.prefix(8)).joined(separator: "\n"), forKey: "recentFoods")
    }

    private var searched: [FoodItem] {
        searchText.isEmpty ? foods : foods.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            List {
                if !recentNames.isEmpty {
                    Section("Недавние") {
                        ForEach(recentNames, id: \.self) { name in
                            if let food = foods.first(where: { $0.name == name }) {
                                row(food)
                            }
                        }
                    }
                }
                Section("Избранное") {
                    let favs = foods.filter(\.isFavorite)
                    if favs.isEmpty {
                        Text("Нет избранных").font(.footnote).foregroundStyle(.secondary)
                    } else {
                        ForEach(favs) { row($0) }
                    }
                }
                Section("Все продукты") {
                    ForEach(searched.sorted { $0.name < $1.name }) { row($0) }
                }
                Section {
                    Button("Создать свой продукт") { showCreate = true }
                }
            }
            .searchable(text: $searchText, prompt: "Поиск продукта")
            .navigationTitle("Добавить еду")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Закрыть") { dismiss() } }
            }
            .sheet(item: $selectedFood) { food in
                PortionSheet(food: food, dayStart: dayStart) { markRecent(food.name) }
            }
            .sheet(isPresented: $showCreate) {
                CreateFoodView()
            }
        }
    }

    @ViewBuilder
    private func row(_ food: FoodItem) -> some View {
        Button {
            selectedFood = food
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(food.name).foregroundStyle(.primary)
                    Text(food.isPiece ? "на 1 шт" : "на 100 г: \(Int(food.kcal100)) ккал")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                Text("\(Int(food.kcal100)) ккал")
                    .font(.callout.monospacedDigit())
                    .foregroundStyle(.secondary)
                Button {
                    food.isFavorite.toggle()
                    try? modelContext.save()
                } label: {
                    Image(systemName: food.isFavorite ? "star.fill" : "star")
                        .foregroundStyle(.yellow)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Избранное")
            }
        }
    }
}

/// Выбор порции и приёма пищи (пресеты 50/100/150/200 или штуки).
struct PortionSheet: View {

    let food: FoodItem
    let dayStart: Date
    let onAdd: () -> Void

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var mealType: MealType = .breakfast
    @State private var grams = 100.0
    @State private var pieces = 1.0
    @State private var custom = ""

    private var presets: [Double] { food.isPiece ? [1, 2, 3, 5] : [50, 100, 150, 200] }

    var body: some View {
        NavigationStack {
            Form {
                Section(food.name) {
                    Picker("Приём пищи", selection: $mealType) {
                        ForEach(MealType.allCases, id: \.self) { Text($0.displayName).tag($0) }
                    }
                }
                if food.isPiece {
                    Section("Количество") {
                        Picker("Штук", selection: $pieces) {
                            ForEach(presets, id: \.self) { Text("\(Int($0)) шт").tag($0) }
                        }
                        .pickerStyle(.segmented)
                    }
                } else {
                    Section("Граммовка") {
                        Picker("Граммы", selection: $grams) {
                            ForEach(presets, id: \.self) { Text("\(Int($0)) г").tag($0) }
                        }
                        .pickerStyle(.segmented)
                        TextField("Своё значение, г", text: $custom).keyboardType(.numberPad)
                    }
                }
                Section {
                    LabeledContent("Калории", value: Formatters.kcal(portionKcal))
                }
            }
            .navigationTitle("Порция")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Добавить") {
                        let timestamp = min(Date(), dayStart.addingTimeInterval(86_399))
                        modelContext.insert(MealEntry(
                            timestamp: timestamp, mealType: mealType,
                            grams: food.isPiece ? 0 : effectiveGrams, pieces: pieces, food: food
                        ))
                        try? modelContext.save()
                        onAdd()
                        dismiss()
                    }
                }
            }
            .onAppear {
                let hour = Calendar.current.component(.hour, from: Date())
                mealType = hour < 11 ? .breakfast : (hour < 15 ? .lunch : (hour < 20 ? .dinner : .snack))
            }
        }
    }

    private var effectiveGrams: Double {
        Double(custom.replacingOccurrences(of: ",", with: ".")) ?? grams
    }

    private var portionKcal: Double {
        MealMath.portion(per100: food.kcal100, grams: effectiveGrams, isPiece: food.isPiece, pieces: pieces)
    }
}
