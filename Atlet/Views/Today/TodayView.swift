import AtletCore
import SwiftData
import SwiftUI

/// Главный экран «Сегодня» (спека §6.1).
struct TodayView: View {

    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @Query private var sessions: [WorkoutSession]
    @Query private var sleeps: [SleepRecord]
    @Query private var measurements: [BodyMeasurement]

    @AppStorage("trainingWeekdays") private var trainingWeekdays = "2,4,6"
    @AppStorage("firstLabel") private var firstLabel = "A"

    private var profile: UserProfile? { profiles.first }

    private var calendar: Calendar { .current }

    private var todayStart: Date { calendar.startOfDay(for: Date()) }

    private var mealsToday: [MealEntry] {
        let end = todayStart.addingTimeInterval(86_400)
        return (try? modelContext.fetch(FetchDescriptor<MealEntry>()))?.filter {
            $0.timestamp >= todayStart && $0.timestamp < end
        } ?? []
    }

    private var eatenKcal: Double { mealsToday.reduce(0) { $0 + $1.kcal } }
    private var protein: Double { mealsToday.reduce(0) { $0 + $1.proteinG } }
    private var carbFatKcal: Double { mealsToday.reduce(0) { $0 + ($1.carbG * 4 + $1.fatG * 9) } }

    private var lastNightSleep: SleepRecord? {
        sleeps.sorted { $0.nightDate > $1.nightDate }.first
    }

    private var currentWeight: BodyMeasurement? {
        measurements.filter { $0.type == .weight }.sorted { $0.date > $1.date }.first
    }

    private var weight7dDelta: Double? {
        let weights = measurements.filter { $0.type == .weight }.sorted { $0.date < $1.date }
        guard let last = weights.last, weights.count >= 2 else { return nil }
        let weekAgo = Date().addingTimeInterval(-7 * 86_400)
        guard let then = weights.reversed().first(where: { $0.date <= weekAgo }) ?? weights.first else { return nil }
        return last.value - then.value
    }

    private var scheduledToday: String? {
        let completedToday = Set(
            sessions.filter { $0.isFinished && calendar.isDate($0.startedAt, inSameDayAs: Date()) }
                .compactMap(\.dayLabel)
        )
        var weekdays = Set(trainingWeekdays.split(separator: ",").compactMap { Int($0) })
        if weekdays.isEmpty { weekdays = [2, 4, 6] }
        let labels = firstLabel == "B" ? ["B", "A"] : ["A", "B"]
        return WorkoutPlanner.scheduledLabel(
            for: Date(), trainingWeekdays: weekdays, labels: labels, completedToday: completedToday, calendar: calendar
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    workoutCard
                    nutritionCard
                    sleepCard
                    weightCard
                }
                .padding(.horizontal)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Сегодня")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Настройки")
                }
            }
        }
    }

    private var workoutCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let label = scheduledToday {
                Text("Запланирована тренировка \(label)")
                    .font(.headline)
                NavigationLink {
                    TodayWorkoutPlaceholder(label: label)
                } label: {
                    Text("Начать тренировку")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            } else {
                Text("Сегодня дня отдыха")
                    .font(.headline)
                Text("Следующая тренировка по графику.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var nutritionCard: some View {
        HStack(spacing: 16) {
            CalorieRingsView(
                eatenKcal: eatenKcal,
                targetKcal: profile?.targetKcal ?? 0,
                protein: protein,
                proteinTarget: profile?.targetProteinG ?? 0,
                carbFatKcal: carbFatKcal,
                carbFatTarget: {
                    guard let p = profile else { return 0 }
                    return p.targetCarbG * 4 + p.targetFatG * 9
                }()
            )
            VStack(alignment: .leading, spacing: 6) {
                Text("Питание").font(.headline)
                Text("Белки: \(Int(protein)) / \(Int(profile?.targetProteinG ?? 0)) г")
                    .font(.subheadline).foregroundStyle(.secondary)
                Text("Осталось: \(Formatters.kcal(max((profile?.targetKcal ?? 0) - eatenKcal, 0)))")
                    .font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var sleepCard: some View {
        StatCard(
            title: "Сон прошлой ночи",
            value: lastNightSleep.map { String(format: "%.1f ч", $0.durationHours).replacingOccurrences(of: ".", with: ",") } ?? "Нет записи",
            systemImage: "bed.double.fill",
            detail: lastNightSleep.map {
                $0.source == .healthKit ? "Из Apple Здоровья" : "Введено вручную"
            }
        )
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var weightCard: some View {
        StatCard(
            title: "Вес тела",
            value: currentWeight.map { Formatters.kg($0.value) } ?? "Нет записи",
            systemImage: "scalemass.fill",
            detail: weight7dDelta.map { d in
                let sign = d >= 0 ? "+" : "−"
                return "За 7 дней: \(sign)\(String(format: "%.1f", abs(d)).replacingOccurrences(of: ".", with: ",")) кг"
            }
        )
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

/// Временная заглушка режима тренировки — заменяется в Task 11.
struct TodayWorkoutPlaceholder: View {
    let label: String

    var body: some View {
        ContentUnavailableView(
            "Тренировка \(label)",
            systemImage: "dumbbell",
            description: Text("Режим тренировки появится после сборки приложения в CI.")
        )
    }
}
