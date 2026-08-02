//
//  HealthKitService.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 20/04/2026.
//
//  Wraps Apple's HealthKit framework to read health data from the device.
//  The user must grant explicit permission for each data type, this is
//  enforced by iOS and cannot be bypassed, ensuring informed consent.
//  Conforms to HealthKitServiceProtocol for testability with mock data.

//

import Foundation
import HealthKit

final class HealthKitService: HealthKitServiceProtocol {

    // The central HealthKit store.
    private let healthStore = HKHealthStore()

    // HKHealthStore.statusForAuthorizationRequest(toShare:read:) is not
    // reliable for read-only requests (toShare: [] here). it's designed
    // around share/write types, and can keep reporting ".shouldRequest" for
    // read-only types even after the user has already responded. Since
    // HealthKit deliberately never tells an app whether read access was
    // granted or denied. Tracking "have we already asked" ourselves, once,
    // is what actually stops requestAuthorization from re-presenting its
    // system UI on every screen navigation.
    // This is a UI bug fix
    private let hasRequestedKey = "com.medmonitor.hasRequestedHealthKitAuthorization"
    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    // - Data Types
    // All the HealthKit quantity types we want to read.
    // These must match what you declared in the HealthKit capability.
    private var readTypes: Set<HKSampleType> {
        let types: [HKQuantityType?] = [
            HKQuantityType.quantityType(forIdentifier: .stepCount),
            HKQuantityType.quantityType(forIdentifier: .heartRate),
            HKQuantityType.quantityType(forIdentifier: .heartRateVariabilitySDNN),
            HKQuantityType.quantityType(forIdentifier: .oxygenSaturation),
            HKQuantityType.quantityType(forIdentifier: .restingHeartRate),
            HKQuantityType.quantityType(forIdentifier: .walkingHeartRateAverage),
            HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning),
            HKQuantityType.quantityType(forIdentifier: .bloodPressureSystolic),
            HKQuantityType.quantityType(forIdentifier: .bloodPressureDiastolic),
            HKQuantityType.quantityType(forIdentifier: .vo2Max)
        ]
        return Set(types.compactMap { $0 })
    }

    // mL/(kg·min) is the standard VO2 Max unit.
    private var vo2MaxUnit: HKUnit {
        HKUnit(from: "mL/kg*min")
    }

    // - Request Permissions:
    // UI BUG FIX:
    // Presents the system permission dialog to the user. but only if it
    // hasn't already been shown for every type in readTypes. Several
    // ViewModels call this from .task, which re-fires every time a tab is
    // switched (MainTabView rebuilds its ViewModels on every switch). This was
    // a majour UI bug as without this check the HealthKit privacy
    // screen would briefly flash on-screen on every single navigation even after permission had
    // already been granted.
  
    func requestPermissions() async throws {
        guard HKHealthStore.isHealthDataAvailable() else {
            throw HealthKitError.notAvailable
        }

        guard !userDefaults.bool(forKey: hasRequestedKey) else {
            return
        }

        print("Requesting HealthKit read access for \(readTypes.count) types:")
        for type in readTypes {
            print("  - \(type.identifier)")
        }

        try await healthStore.requestAuthorization(toShare: [], read: readTypes)
        userDefaults.set(true, forKey: hasRequestedKey)
    }

    //  - Fetch Today's Steps
    // Returns the cumulative step count for today using a statistics query.
    func fetchTodaySteps() async throws -> Double {
        guard let stepsType = HKQuantityType.quantityType(forIdentifier: .stepCount) else {
            throw HealthKitError.dataTypeNotAvailable
        }
        return try await fetchTodayStatistic(for: stepsType, unit: HKUnit.count())
    }

    //  - Fetch Heart Rate
    // Returns the most recent heart rate sample in BPM.
    func fetchHeartRate() async throws -> Double {
        guard let hrType = HKQuantityType.quantityType(forIdentifier: .heartRate) else {
            throw HealthKitError.dataTypeNotAvailable
        }
        return try await fetchMostRecentSample(for: hrType, unit: HKUnit.count().unitDivided(by: .minute()))
    }

    // - Fetch Heart Rate Variability
    func fetchHeartRateVariability() async throws -> Double {
        guard let hrvType = HKQuantityType.quantityType(forIdentifier: .heartRateVariabilitySDNN) else {
            throw HealthKitError.dataTypeNotAvailable
        }
        return try await fetchMostRecentSample(for: hrvType, unit: HKUnit.secondUnit(with: .milli))
    }

    // - Fetch Oxygen Saturation
    func fetchOxygenSaturation() async throws -> Double {
        guard let o2Type = HKQuantityType.quantityType(forIdentifier: .oxygenSaturation) else {
            throw HealthKitError.dataTypeNotAvailable
        }
        // HealthKit returns SpO2 as a fraction (0.0–1.0), multiply by 100 for percentage.
        let value = try await fetchMostRecentSample(for: o2Type, unit: HKUnit.percent())
        return value * 100
    }

    // - Fetch Resting Heart Rate
    func fetchRestingHeartRate() async throws -> Double {
        guard let rhrType = HKQuantityType.quantityType(forIdentifier: .restingHeartRate) else {
            throw HealthKitError.dataTypeNotAvailable
        }
        return try await fetchMostRecentSample(for: rhrType, unit: HKUnit.count().unitDivided(by: .minute()))
    }

    //  - Fetch Walking Heart Rate
    func fetchWalkingHeartRate() async throws -> Double {
        guard let whrType = HKQuantityType.quantityType(forIdentifier: .walkingHeartRateAverage) else {
            throw HealthKitError.dataTypeNotAvailable
        }
        return try await fetchMostRecentSample(for: whrType, unit: HKUnit.count().unitDivided(by: .minute()))
    }

    //  - Fetch Walking + Running Distance
    func fetchWalkingRunningDistance() async throws -> Double {
        guard let distType = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning) else {
            throw HealthKitError.dataTypeNotAvailable
        }
        return try await fetchTodayStatistic(for: distType, unit: HKUnit.meter())
    }
    
    // - Fetch BP

    func fetchBP() async throws -> (systolic: Double, diastolic: Double) {
        guard let systolicType = HKQuantityType.quantityType(forIdentifier: .bloodPressureSystolic),
              let diastolicType = HKQuantityType.quantityType(forIdentifier: .bloodPressureDiastolic) else {
            throw HealthKitError.dataTypeNotAvailable
        }

        let systolic = try await fetchMostRecentSample(for: systolicType, unit: HKUnit.millimeterOfMercury())
        let diastolic = try await fetchMostRecentSample(for: diastolicType, unit: HKUnit.millimeterOfMercury())

        return (systolic: systolic, diastolic: diastolic)
    }

    //  - Fetch Cardio Fitness (VO2 Max)
    // Returns the most recent VO2 Max sample. Apple Watch estimates this
    // automatically from outdoor walks/runs, so most Watch wearers with
    // enough history will have a value here without doing anything extra.
    func fetchCardioFitness() async throws -> Double {
        guard let vo2MaxType = HKQuantityType.quantityType(forIdentifier: .vo2Max) else {
            throw HealthKitError.dataTypeNotAvailable
        }
        return try await fetchMostRecentSample(for: vo2MaxType, unit: vo2MaxUnit)
    }

    // - Fetch Cardio Fitness History
    // Returns every VO2 Max sample recorded in the last `daysBack` days,
    // oldest first, so it can be plotted as a trend line.
    func fetchCardioFitnessHistory(daysBack: Int) async throws -> [(date: Date, vo2Max: Double)] {
        guard let vo2MaxType = HKQuantityType.quantityType(forIdentifier: .vo2Max) else {
            throw HealthKitError.dataTypeNotAvailable
        }

        let now = Date()
        guard let start = Calendar.current.date(byAdding: .day, value: -daysBack, to: now) else {
            throw HealthKitError.dataTypeNotAvailable
        }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: now, options: .strictStartDate)
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: true)

        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(sampleType: vo2MaxType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: [sortDescriptor]) { [vo2MaxUnit] _, samples, error in
                if let error {
                    continuation.resume(throwing: HealthKitError.queryFailed(error))
                    return
                }

                let readings = (samples as? [HKQuantitySample] ?? []).map { sample in
                    (date: sample.endDate, vo2Max: sample.quantity.doubleValue(for: vo2MaxUnit))
                }
                continuation.resume(returning: readings)
            }
            healthStore.execute(query)
        }
    }

    // - Fetch Steps History
    // Returns one cumulative step total per day for the last `daysBack`
    // days, oldest first. Unlike VO2 Max (one sample per reading), steps
    // accumulate from many samples throughout a day, so this needs a
    // day-bucketed sum (HKStatisticsCollectionQuery) rather than a plain
    // sample query — the same query type Apple's own Health app uses to
    // build its daily step history.
    func fetchStepsHistory(daysBack: Int) async throws -> [(date: Date, steps: Double)] {
        guard let stepsType = HKQuantityType.quantityType(forIdentifier: .stepCount) else {
            throw HealthKitError.dataTypeNotAvailable
        }

        let calendar = Calendar.current
        let now = Date()
        guard let start = calendar.date(byAdding: .day, value: -daysBack, to: calendar.startOfDay(for: now)) else {
            throw HealthKitError.dataTypeNotAvailable
        }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: now, options: .strictStartDate)
        var dailyInterval = DateComponents()
        dailyInterval.day = 1

        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsCollectionQuery(
                quantityType: stepsType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum,
                anchorDate: calendar.startOfDay(for: start),
                intervalComponents: dailyInterval
            )

            query.initialResultsHandler = { _, results, error in
                if let error {
                    continuation.resume(throwing: HealthKitError.queryFailed(error))
                    return
                }

                var readings: [(date: Date, steps: Double)] = []
                results?.enumerateStatistics(from: start, to: now) { statistics, _ in
                    let steps = statistics.sumQuantity()?.doubleValue(for: HKUnit.count()) ?? 0
                    readings.append((date: statistics.startDate, steps: steps))
                }
                continuation.resume(returning: readings)
            }

            healthStore.execute(query)
        }
    }

    //  - Private Helpers

    // Fetches a cumulative statistic for today (e.g. total steps, total distance).
    // Uses HKStatisticsQuery with .cumulativeSum.
    private func fetchTodayStatistic(for type: HKQuantityType, unit: HKUnit) async throws -> Double {
        let now = Date()
        let startOfDay = Calendar.current.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: now, options: .strictStartDate)

        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, error in
                if let error {
                    continuation.resume(throwing: HealthKitError.queryFailed(error))
                    return
                }

                let value = result?.sumQuantity()?.doubleValue(for: unit) ?? 0
                continuation.resume(returning: value)
            }
            healthStore.execute(query)
        }
    }

    // Fetches the most recent single sample for a given type (e.g. latest heart rate).
    // Sorted by date descending.
    private func fetchMostRecentSample(for type: HKQuantityType, unit: HKUnit) async throws -> Double {
        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)

        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(sampleType: type, predicate: nil, limit: 1, sortDescriptors: [sortDescriptor]) { _, samples, error in
                if let error {
                    continuation.resume(throwing: HealthKitError.queryFailed(error))
                    return
                }

                guard let sample = samples?.first as? HKQuantitySample else {
                    continuation.resume(returning: 0)
                    return
                }

                continuation.resume(returning: sample.quantity.doubleValue(for: unit))
            }
            healthStore.execute(query)
        }
    }
}

//  - HealthKit Errors
enum HealthKitError: LocalizedError {
    case notAvailable
    case dataTypeNotAvailable
    case queryFailed(Error)

    var errorDescription: String? {
        switch self {
        case .notAvailable:
            return "HealthKit is not available on this device."
        case .dataTypeNotAvailable:
            return "The requested health data type is not available."
        case .queryFailed(let error):
            return "HealthKit query failed: \(error.localizedDescription)"
        }
    }
}

