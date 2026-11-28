import AtletCore
import SwiftData
import SwiftUI

/// Дневник питания (спека §6.3): кольца, приёмы пищи, повтор вчерашнего дня.
struct NutritionView: View {

    @Environment(\.modelContext) private var modelContext
    @Query private var meals: [MealEntry]
    @Query private var profiles: [UserProfile]

    @State private var dayOffset = 0
    @State private var showAddFood = false
    @State private var confirmRepeat = false
    @State private var repeatDone = false

    private var profile: UserProfile? { profiles.first }
    private var calendar: Calendar { .current }

    private var dayStart: Date {
        calendar.startOfDay(for: calendar.date(byAdding: .day, value: dayOffset, to: Date()) ?? Date())
    }

    private var dayMeals: [MealEntry] {
        let end = dayStart.addingTimeInterval(86_400)
        return meals.filter { $0.timestamp >= dayStart && $0.timestamp < end }
    }

    private var totals: (kcal: Double, p: Double, f: Double, c: Double) {
        dayMeals.reduce(into: (0.0, 0.0, 0.0, 0.0)) { acc, meal in
            acc.kcal += meal.kcal; acc.p += meal.proteinG; acc.f += meal.fatG; acc.c += meal.carbG
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            daySwitcher
            List {
                Section {
                    ringsHeader
                }
                .listRowBackground(Color.clear)
                ForEach(MealType.allCases, id: \.self) { type in
                    mealSection(type)
                }
                Section {
                    Button("Повторить вчерашний день") { confirmRepeat = true }
                        .disabled(yesterdayMeals.isEmpty)
                }
            }
        }
        .navigationTitle("Питание")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddFood = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Добавить еду")
            }
        }
        .sheet(isPresented: $showAddFood) {
            AddFoodView(dayStart: dayStart)
        }
        .confirmationDialog("Скопировать все приёмы пищи вчерашнего дня?", isPresented: $confirmRepeat, titleVisibility: .visible) {
            Button("Скопировать", action: repeatYesterday)
            Button("Отмена", role: .cancel) {}
        }
        .alert("Готово", isPresented: $repeatDone) {
            Button("ОК", role: .cancel) {}
        } message: {
            Text("Приёмы пищи вчерашнего дня скопированы.")
        }
    }

    private var yesterdayMeals: [MealEntry] {
        let yStart = dayStart.addingTimeInterval(-86_400)
        let yEnd = dayStart
        return meals.filter { $0.timestamp >= yStart && $0.timestamp < yEnd }
    }

    private var daySwitcher: some View {
        HStack {
            Button {
                dayOffset -= 1
            } label: {
                Image(systemName: "chevron.left")
            }
            .accessibilityLabel("Предыдущий день")
            Spacer()
            Text(dayOffset == 0 ? "Сегодня" : Formatters.weekdayDate.string(from:dayStart))
                .font(.headline)
            Spacer()
            Button {
                dayOffset += 1
            } label: {
                Image(systemName: "chevron.right")
            }
            .disabled(dayOffset >= 0)
            .accessibilityLabel("Следующий день")
        }
        .padding()
    }

    private var ringsHeader: some View {
        HStack(spacing: 16) {
            CalorieRingsView(
                eatenKcal: totals.kcal,
                targetKcal: profile?.targetKcal ?? 0,
                protein: totals.p,
                proteinTarget: profile?.targetProteinG ?? 0,
                carbFatKcal: totals.c * 4 + totals.f * 9,
                carbFatTarget: {
                    guard let p = profile else { return 0 }
                    return p.targetCarbG * 4 + p.targetFatG * 9
                }()
            )
            VStack(alignment: .leading, spacing: 4) {
                LabeledContent("Белки", value: "\(Int(totals.p)) / \(Int(profile?.targetProteinG ?? 0)) г")
                LabeledContent("Жиры", value: "\(Int(totals.f)) / \(Int(profile?.targetFatG ?? 0)) г")
                LabeledContent("Углеводы", value: "\(Int(totals.c)) / \(Int(profile?.targetCarbG ?? 0)) г")
            }
            .font(.subheadline)
            Spacer()
        }
        .padding(.vertical, 8)
    }

    @ViewBuilder
    private func mealSection(_ type: MealType) -> some View {
        let items = dayMeals.filter { $0.mealType == type }.sorted { $0.timestamp < $1.timestamp }
        Section(type.displayName) {
            ForEach(items, id: \.persistentModelID) { meal in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(meal.food?.name ?? "Продукт")
                        Text(meal.food?.isPiece == true ? "\(Int(meal.pieces)) шт" : Formatters.grams(meal.grams))
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(Formatters.kcal(meal.kcal))
                        .font(.callout.monospacedDigit())
                }
                .swipeActions(edge: .trailing) {
                    Button(role: .destructive) {
                        contextDelete(meal)
                    } label: {
                        Label("Удалить", systemImage: "trash")
                    }
                }
            }
            if items.isEmpty {
                Text("Не добавлено").font(.footnote).foregroundStyle(.secondary)
            }
        }
    }

    private func contextDelete(_ meal: MealEntry) {
        modelContext.delete(meal)
        try? modelContext.save()
    }

    private func repeatYesterday() {
        for meal in yesterdayMeals {
            modelContext.insert(MealEntry(
                timestamp: Date(), mealType: meal.mealType,
                grams: meal.grams, pieces: meal.pieces, food: meal.food
            ))
        }
        try? modelContext.save()
        repeatDone = true
    }
}
