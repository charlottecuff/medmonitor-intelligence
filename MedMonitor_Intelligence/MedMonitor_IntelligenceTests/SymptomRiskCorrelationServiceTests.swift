//
//  SymptomRiskCorrelationServiceTests.swift
//  MedMonitor_IntelligenceTests
//
//  Created by Charlotte on 14/07/2026.
//
//  Unit tests for the symptom/risk-timestamp correlation logic.


import Testing
import Foundation
@testable import MedMonitor_Intelligence

struct SymptomRiskCorrelationServiceTests {

    let service = SymptomRiskCorrelationService()
    let testUserId = UUID()
    let riskTimestamp = Date()

    private func makeSymptom(hoursOffset: Double, type: SymptomType = .chestPain) -> Symptom {
        let timestamp = riskTimestamp.addingTimeInterval(hoursOffset * 3600)
        return Symptom(userId: testUserId, timestamp: timestamp, type: type, severity: 3)
    }

    private func makeRiskScore() -> RiskScore {
        RiskScore(
            userId: testUserId,
            timestamp: riskTimestamp,
            riskScore: 50,
            riskLevel: .medium,
            confidence: 0.85,
            confidenceInterval: ConfidenceInterval(lower: 45, upper: 55),
            featureImportance: [:],
            topRiskFactors: [],
            trend: nil,
            changePercentage: nil
        )
    }

    @Test func symptomBeforeRiskScoreWithinWindowIsIncluded() {
        let risk = makeRiskScore()
        let symptom = makeSymptom(hoursOffset: -24) // 1 day before

        let result = service.nearbySymptoms(for: risk, in: [symptom])

        #expect(result.count == 1)
    }

    @Test func symptomAfterRiskScoreWithinWindowIsIncluded() {
        let risk = makeRiskScore()
        let symptom = makeSymptom(hoursOffset: 24) // 1 day after

        let result = service.nearbySymptoms(for: risk, in: [symptom])

        #expect(result.count == 1)
    }

    @Test func symptomExactlyAtRiskScoreTimestampIsIncluded() {
        let risk = makeRiskScore()
        let symptom = makeSymptom(hoursOffset: 0)

        let result = service.nearbySymptoms(for: risk, in: [symptom])

        #expect(result.count == 1)
    }

    @Test func symptomFarOutsideWindowIsExcluded() {
        let risk = makeRiskScore()
        let symptom = makeSymptom(hoursOffset: -240) // 10 days before

        let result = service.nearbySymptoms(for: risk, in: [symptom])

        #expect(result.isEmpty)
    }

    @Test func symptomExactlyAtWindowBoundaryIsIncluded() {
        // The window is 48 hours — a symptom exactly 48 hours away should
        // still count, since the comparison is <=, not <.
        let risk = makeRiskScore()
        let symptom = makeSymptom(hoursOffset: 48)

        let result = service.nearbySymptoms(for: risk, in: [symptom])

        #expect(result.count == 1)
    }

    @Test func symptomJustOutsideWindowBoundaryIsExcluded() {
        let risk = makeRiskScore()
        let symptom = makeSymptom(hoursOffset: 48.017) // 48 hours + 1 minute

        let result = service.nearbySymptoms(for: risk, in: [symptom])

        #expect(result.isEmpty)
    }

    @Test func mixedSymptomsAreFilteredAndSortedChronologically() {
        let risk = makeRiskScore()
        let farBefore = makeSymptom(hoursOffset: -100)   // outside window
        let nearBefore = makeSymptom(hoursOffset: -10)   // inside window
        let nearAfter = makeSymptom(hoursOffset: 5)      // inside window
        let farAfter = makeSymptom(hoursOffset: 100)     // outside window

        let result = service.nearbySymptoms(
            for: risk,
            in: [farAfter, nearAfter, farBefore, nearBefore] // shuffled input order
        )

        #expect(result.count == 2)
        #expect(result[0].timestamp < result[1].timestamp) // chronological order
        #expect(result[0].timestamp == nearBefore.timestamp)
        #expect(result[1].timestamp == nearAfter.timestamp)
    }

    @Test func emptySymptomListReturnsEmptyResult() {
        let risk = makeRiskScore()

        let result = service.nearbySymptoms(for: risk, in: [])

        #expect(result.isEmpty)
    }
}
