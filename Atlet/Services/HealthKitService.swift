import Foundation
import HealthKit
import Observation

/// Обёртка HealthKit (спека §7). Приложение полностью работает без HealthKit:
/// все вызовы ловят ошибки и возвращают fallback, никакого force-unwrap (Review Focus п.6).
@Observable
final class HealthKitService {

    static let shared = HealthKitService()

    private let store: HKHealthStore?

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() && store != nil }

    init() {
        store = HKHealthStore.isHealthDataAvailable() ? HKHealthStore() : nil
    }

    private var readTypes: Set<HKObjectType> {
        var types = Set<HKObjectType>()
        if let sleep = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) { types.insert(sleep) }
        if let weight = HKObjectType.quantityType(forIdentifier: .bodyMass) { types.insert(weight) }
        if let steps = HKObjectType.quantityType(forIdentifier: .stepCount) { types.insert(steps) }
        return types
    }

    private var writeTypes: Set<HKSampleType> {
        var types = Set<HKSampleType>()
        if let weight = HKObjectType.quantityType(forIdentifier: .bodyMass) { types.insert(weight) }
        let workout = HKObjectType.workoutType()
        types.insert(workout)
        return types
    }

    /// Запрос разрешений на чтение сна/веса/шагов и запись веса/тренировок.
    func requestAuthorization() async -> Bool {
        guard let store else { return false }
        return await withCheckedContinuation { continuation in
            store.requestAuthorization(toShare: writeTypes, read: readTypes) { ok, _ in
                continuation.resume(returning: ok)
            }
        }
    }

    func saveBodyWeight(_ kg: Double, at date: Date) async {
        guard let store,
              let type = HKObjectType.quantityType(forIdentifier: .bodyMass) else { return }
        let quantity = HKQuantity(unit: .gramUnit(with: .kilo), doubleValue: kg)
        let sample = HKQuantitySample(type: type, quantity: quantity, start: date, end: date)
        do {
            try await store.save(sample)
        } catch {
            Logger.healthkit.error("saveBodyWeight failed: \(error.localizedDescription)")
        }
    }

    func saveWorkout(start: Date, end: Date) async {
        guard let store else { return }
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .traditionalStrengthTraining
        configuration.locationType = .indoor
        do {
            let builder = HKWorkoutBuilder(healthStore: store, configuration: configuration, device: .local())
            try await builder.beginCollection(at: start)
            try await builder.endCollection(at: end)
            _ = try await builder.finishWorkout()
        } catch {
            Logger.healthkit.error("saveWorkout failed: \(error.localizedDescription)")
        }
    }

    /// Сон за последние N дней: (bedTime, wake, часы) по ночам.
    func readSleepLast(days: Int) async -> [(bedTime: Date?, wake: Date?, hours: Double)] {
        guard let store,
              let type = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else { return [] }
        let since = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        let predicate = HKQuery.predicateForSamples(withStart: since, end: nil)
        let sleepStageAsleep = [
            HKCategoryValueSleepAnalysis.asleepCore.rawValue,
            HKCategoryValueSleepAnalysis.asleepDeep.rawValue,
            HKCategoryValueSleepAnalysis.asleepREM.rawValue,
        ]
        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: 500, sortDescriptors: nil) { _, samples, _ in
                let categorySamples = (samples as? [HKCategorySample]) ?? []
                var grouped: [Date: [(Date, Date)]] = [:]
                for sample in categorySamples where sleepStageAsleep.contains(sample.value) {
                    let night = Calendar.current.startOfDay(for: sample.endDate)
                    grouped[night, default: []].append((sample.startDate, sample.endDate))
                }
                let result: [(bedTime: Date?, wake: Date?, hours: Double)] = grouped.sorted { $0.key > $1.key }.map { _, spans in
                    let bed = spans.map(\.0).min()
                    let wake = spans.map(\.1).max()
                    let seconds = spans.reduce(0.0) { $0 + $1.1.timeIntervalSince($1.0) }
                    return (bedTime: bed, wake: wake, hours: seconds / 3600)
                }
                continuation.resume(returning: result)
            }
            store.execute(query)
        }
    }

    /// Последние измерения веса из Здоровья.
    func readRecentWeight(limit: Int) async -> [(date: Date, kg: Double)] {
        guard let store,
              let type = HKObjectType.quantityType(forIdentifier: .bodyMass) else { return [] }
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: type, predicate: nil, limit: limit, sortDescriptors: [sort]) { _, samples, _ in
                let result: [(date: Date, kg: Double)] = ((samples as? [HKQuantitySample]) ?? []).map { sample in
                    (date: sample.endDate, kg: sample.quantity.doubleValue(for: .gramUnit(with: .kilo)))
                }
                continuation.resume(returning: result)
            }
            store.execute(query)
        }
    }
}

import os

private extension Logger {
    static let healthkit = Logger(subsystem: "Atlet", category: "HealthKit")
}
