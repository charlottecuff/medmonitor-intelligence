//
//  HealthRepository.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 20/04/2026.
//
//  Combines HealthKit (live device data) and Core Data.
//  ViewModels call fetchTodayMetrics() and get a single HealthMetrics struct
//  without knowing where each value came from.
//  This is the Repository pattern with multiple data sources.

import Foundation
import CoreData

final class HealthRepository {

    private let healthKitService: HealthKitServiceProtocol
    private let persistenceService: PersistenceService

    init(healthKitService: HealthKitServiceProtocol, persistenceService: PersistenceService) {
        self.healthKitService = healthKitService
        self.persistenceService = persistenceService
    }

    // - Request Permissions
    func requestPermissions() async throws {
        try await healthKitService.requestPermissions()
    }

    //  - Fetch Today's Metrics
    // Pulls all health data from HealthKit and assembles a single HealthMetrics snapshot.
    // Each fetch is independent so they run concurrently using async let.
    // async let - allows for muiltple task to happen at once
    func fetchTodayMetrics() async throws -> HealthMetrics {
        async let steps = healthKitService.fetchTodaySteps()
        async let heartRate = healthKitService.fetchHeartRate()
        async let hrv = healthKitService.fetchHeartRateVariability()
        async let spo2 = healthKitService.fetchOxygenSaturation()
        async let restingHR = healthKitService.fetchRestingHeartRate()
        async let walkingHR = healthKitService.fetchWalkingHeartRate()
        async let distance = healthKitService.fetchWalkingRunningDistance()
        async let bp = healthKitService.fetchBP()

        // If a HealthKit type isn't authorised for reading, the query throws
        // HKError.errorNoData rather than returning an empty result — this is
        // intentional on Apple's part, so apps can't tell "access denied"
        // apart from "no data recorded". The failer is treated as  just
        // missing data: default to 0 here rather than failing the entire
        // metrics fetch.
        // The ViewModel fills in the gaps afterward using the
        // user's manually-entered profile values and population averages, from the
        // health profile.
        let bpResult = try? await bp
        let systolicBP = bpResult?.systolic ?? 0
        let diastolicBP = bpResult?.diastolic ?? 0
        
        // no async operations occur within "await" as it is waiting for all the results to return 
        return await HealthMetrics(
            date: Date(),
            steps: (try? await steps) ?? 0,
            heartRate: (try? await heartRate) ?? 0,
            hearRateVariability: (try? await hrv) ?? 0,
            oxygenSaturation: (try? await spo2) ?? 0,
            restingHeartRate: (try? await restingHR) ?? 0,
            walkingHeartRateAverage: (try? await walkingHR) ?? 0,
            walkingAndRunningDistance: (try? await distance) ?? 0,
            bloodPressureSystolic: systolicBP,
            bloodPressureDiastolic: diastolicBP
        )
    }

    // - Cache Metrics
    // Saves a HealthMetrics snapshot to Core Data for historical tracking.
    // Called once per day so the risk trend chart has data points to plot.
    func cacheMetrics(_ metrics: HealthMetrics) {
        let context = persistenceService.viewContext
        let entity = HealthMetricEntity(context: context)
        entity.date = metrics.date
        entity.steps = metrics.steps
        entity.heartRate = metrics.heartRate
        entity.heartRateVariability = metrics.heartRateVariability
        entity.oxygenSaturation = metrics.oxygenSaturation
        entity.restingHeartRate = metrics.restingHeartRate
        entity.walkingHeartRateAverage = metrics.walkingHeartRateAverage
        entity.walkingAndRunningDistance = metrics.walkingAndRunningDistance
        entity.bloodPressureSystolic = metrics.bloodPressureSystolic
        entity.bloodPressureDiastolic = metrics.bloodPressureDiastolic
        persistenceService.saveContext()
    }

    // - Fetch History
    // Returns cached historical metrics, sorted by date descending.
    // Used by the risk trend chart.
    func fetchHistory(limit: Int = 30) -> [HealthMetrics] {
        let context = persistenceService.viewContext
        let request: NSFetchRequest<HealthMetricEntity> = HealthMetricEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        request.fetchLimit = limit

        guard let entities = try? context.fetch(request) else {
            return []
        }
        return entities.map { mapToMetrics(entity: $0) }
    }

    //- Private Mapper
    private func mapToMetrics(entity: HealthMetricEntity) -> HealthMetrics {
        HealthMetrics(
            date: entity.date ?? Date(),
            steps: entity.steps,
            heartRate: entity.heartRate,
            hearRateVariability: entity.heartRateVariability,
            oxygenSaturation: entity.oxygenSaturation,
            restingHeartRate: entity.restingHeartRate,
            walkingHeartRateAverage: entity.walkingHeartRateAverage,
            walkingAndRunningDistance: entity.walkingAndRunningDistance,
            bloodPressureSystolic: entity.bloodPressureSystolic,
            bloodPressureDiastolic: entity.bloodPressureDiastolic
        )
    }
}
