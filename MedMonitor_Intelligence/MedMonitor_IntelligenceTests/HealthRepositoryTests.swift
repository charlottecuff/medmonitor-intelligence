//
//  HealthRepositoryTests.swift
//  MedMonitor_IntelligenceTests
//
//  Created by Charlotte  on 28/07/2026.
//
//  Tests to make sure the app doesn't break when Apple Health won't
//  share data. If the user hasn't given permission for a piece of
//  Health data (like heart rate), Apple Health doesn't actually say
//  "you're not allowed" — it just says "no data available," the exact
//  same message it would give if the data genuinely didn't exist. This
//  means the app can never be 100% sure *why* a piece of data is
//  missing, so it has to treat every missing piece of data the same
//  way: skip it and carry on, rather than giving up on the whole
//  health check just because one piece is missing.
//  These tests use a fake stand-in for Apple Health (instead of the
//  real thing) so we can test this "missing data" scenario reliably,
//  without needing an actual iPhone or Simulator with real Health data.


import Testing
import Foundation
@testable import MedMonitor_Intelligence

// - Mock HealthKitService

private final class MockHealthKitService: HealthKitServiceProtocol {
    var shouldThrow = false
    var stepsToReturn: Double = 8000
    var heartRateToReturn: Double = 72
    var bpToReturn: (systolic: Double, diastolic: Double) = (120, 80)

    private struct MockError: Error {}

    func requestPermissions() async throws {}

    func fetchTodaySteps() async throws -> Double {
        if shouldThrow { throw MockError() }
        return stepsToReturn
    }

    func fetchHeartRate() async throws -> Double {
        if shouldThrow { throw MockError() }
        return heartRateToReturn
    }

    func fetchHeartRateVariability() async throws -> Double {
        if shouldThrow { throw MockError() }
        return 45
    }

    func fetchOxygenSaturation() async throws -> Double {
        if shouldThrow { throw MockError() }
        return 98
    }

    func fetchRestingHeartRate() async throws -> Double {
        if shouldThrow { throw MockError() }
        return 60
    }

    func fetchWalkingHeartRate() async throws -> Double {
        if shouldThrow { throw MockError() }
        return 90
    }

    func fetchWalkingRunningDistance() async throws -> Double {
        if shouldThrow { throw MockError() }
        return 3200
    }

    func fetchBP() async throws -> (systolic: Double, diastolic: Double) {
        if shouldThrow { throw MockError() }
        return bpToReturn
    }
}

// - Tests

struct HealthRepositoryTests {

    private func makeRepository(mock: MockHealthKitService) -> HealthRepository {
        let persistence = PersistenceService(inMemory: true)
        return HealthRepository(healthKitService: mock, persistenceService: persistence)
    }

    @Test func allMetricsArePopulatedWhenHealthKitSucceeds() async throws {
        let mock = MockHealthKitService()
        let repository = makeRepository(mock: mock)

        let metrics = try await repository.fetchTodayMetrics()

        #expect(metrics.steps == 8000)
        #expect(metrics.heartRate == 72)
        #expect(metrics.bloodPressureSystolic == 120)
        #expect(metrics.bloodPressureDiastolic == 80)
    }

    @Test func metricsDegradeToZeroWhenHealthKitThrowsForEveryType() async throws {
        // Simulates the real bug: HealthKit read authorization isn't
        // granted for any type, so every query throws. fetchTodayMetrics()
        // must not propagate that failure — it should still return a
        // HealthMetrics snapshot with every value defaulted to 0, so the
        // caller (RiskPredictionViewModel) can layer manual/population
        // fallbacks on top instead of the whole prediction failing outright.
        let mock = MockHealthKitService()
        mock.shouldThrow = true
        let repository = makeRepository(mock: mock)

        let metrics = try await repository.fetchTodayMetrics()

        #expect(metrics.steps == 0)
        #expect(metrics.heartRate == 0)
        #expect(metrics.hearRateVariability == 0)
        #expect(metrics.oxygenSaturation == 0)
        #expect(metrics.restingHeartRate == 0)
        #expect(metrics.walkingHeartRateAverage == 0)
        #expect(metrics.walkingAndRunningDistance == 0)
        #expect(metrics.bloodPressureSystolic == 0)
        #expect(metrics.bloodPressureDiastolic == 0)
    }

    @Test func fetchTodayMetricsDoesNotThrowEvenWhenAllQueriesFail() async {
        // The whole point of the fix: this must complete without throwing,
        // even though every underlying HealthKit call fails.
        let mock = MockHealthKitService()
        mock.shouldThrow = true
        let repository = makeRepository(mock: mock)

        await #expect(throws: Never.self) {
            _ = try await repository.fetchTodayMetrics()
        }
    }

    @Test func cachedMetricsCanBeRetrievedAfterSaving() {
        let mock = MockHealthKitService()
        let repository = makeRepository(mock: mock)

        let metrics = HealthMetrics(
            date: Date(),
            steps: 5000,
            heartRate: 70,
            hearRateVariability: 40,
            oxygenSaturation: 97,
            restingHeartRate: 58,
            walkingHeartRateAverage: 88,
            walkingAndRunningDistance: 2500,
            bloodPressureSystolic: 118,
            bloodPressureDiastolic: 76
        )
        repository.cacheMetrics(metrics)

        let history = repository.fetchHistory(limit: 10)

        #expect(history.count == 1)
        #expect(history.first?.steps == 5000)
        #expect(history.first?.bloodPressureSystolic == 118)
    }
}
