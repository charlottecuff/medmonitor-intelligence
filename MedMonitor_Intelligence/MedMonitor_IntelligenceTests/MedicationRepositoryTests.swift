//
//  MedicationRepositoryTests.swift
//  MedMonitor_IntelligenceTests
//
//  Created by Charlotte on 17/07/2026.
//
//  Tests for the adherence percentage calculation. Unlike
//  StepGoalAnalysisService/SymptomRiskCorrelationService, MedicationRepository
//  talks to Core Data directly, so these use an in-memory persistence stack
//  (the same PersistenceService(inMemory: true) pattern used in previews)
//  rather than being pure, dependency-free unit tests.

import Testing
import Foundation
@testable import MedMonitor_Intelligence

struct MedicationRepositoryTests {

    private func makeRepository() -> MedicationRepository {
        let persistence = PersistenceService(inMemory: true)
        return MedicationRepository(persistenceService: persistence)
    }

    @Test func adherenceIsZeroWhenNoDosesAreExpected() {
        // No scheduled times at all — nothing to expect, so this should
        // return 0 rather than crash from a divide-by-zero.
        let repository = makeRepository()
        let medication = Medication(
            userId: UUID(),
            name: "Test",
            dosage: "10mg",
            scheduledTimes: [],
            startDate: Date()
        )

        #expect(repository.adherencePercentage(for: medication) == 0)
    }

    @Test func newlyAddedMedicationIsNotPenalizedForDaysBeforeItExisted() {
        let repository = makeRepository()
        let userId = UUID()

        // A dose time already past today's grace period, so it counts as
        // "expected" today — but the medication only started today, so
        // this should be the only expected dose, not 29+ from the
        // full lookback window.
        let earlyMorning = Calendar.current.date(byAdding: .hour, value: -6, to: Date())!
        let components = Calendar.current.dateComponents([.hour, .minute], from: earlyMorning)

        let medication = Medication(
            userId: userId,
            name: "Test",
            dosage: "10mg",
            scheduledTimes: [components],
            startDate: Date() // started today
        )
        repository.save(medication)

        repository.logDose(MedicationLog(
            medicationId: medication.id,
            userId: userId,
            scheduledTime: earlyMorning,
            status: .taken
        ))

        #expect(repository.adherencePercentage(for: medication, days: 30) == 100)
    }

    @Test func takingEveryExpectedDoseGivesFullAdherence() {
        let repository = makeRepository()
        let userId = UUID()

        let components = Calendar.current.dateComponents([.hour, .minute], from: Date().addingTimeInterval(-6 * 3600))
        // 5 expected days total: today + 4 previous (the loop runs through
        // to "now" inclusive, so today always counts as one of the days).
        let startDate = Calendar.current.date(byAdding: .day, value: -4, to: Date())!

        let medication = Medication(
            userId: userId,
            name: "Test",
            dosage: "10mg",
            scheduledTimes: [components],
            startDate: startDate
        )
        repository.save(medication)

        for dayOffset in 0...4 {
            let scheduledTime = Calendar.current.date(byAdding: .day, value: -dayOffset, to: Date())!
            repository.logDose(MedicationLog(
                medicationId: medication.id,
                userId: userId,
                scheduledTime: scheduledTime,
                status: .taken
            ))
        }

        #expect(repository.adherencePercentage(for: medication, days: 30) == 100)
    }

    @Test func missingLoggedDosesReducesAdherenceProportionally() {
        let repository = makeRepository()
        let userId = UUID()

        let components = Calendar.current.dateComponents([.hour, .minute], from: Date().addingTimeInterval(-6 * 3600))
        // Same 5-expected-day window as above (today + 4 previous)
        let startDate = Calendar.current.date(byAdding: .day, value: -4, to: Date())!

        let medication = Medication(
            userId: userId,
            name: "Test",
            dosage: "10mg",
            scheduledTimes: [components],
            startDate: startDate
        )
        repository.save(medication)

        // Only log 2 of the 5 expected doses as taken (today and yesterday)
        for dayOffset in 0...1 {
            let scheduledTime = Calendar.current.date(byAdding: .day, value: -dayOffset, to: Date())!
            repository.logDose(MedicationLog(
                medicationId: medication.id,
                userId: userId,
                scheduledTime: scheduledTime,
                status: .taken
            ))
        }

        #expect(repository.adherencePercentage(for: medication, days: 30) == 40) // 2 of 5 expected
    }

    @Test func explicitlyMissedDosesDoNotCountAsTaken() {
        let repository = makeRepository()
        let userId = UUID()

        let components = Calendar.current.dateComponents([.hour, .minute], from: Date().addingTimeInterval(-6 * 3600))
        // 2 expected days total: today + yesterday
        let startDate = Calendar.current.date(byAdding: .day, value: -1, to: Date())!

        let medication = Medication(
            userId: userId,
            name: "Test",
            dosage: "10mg",
            scheduledTimes: [components],
            startDate: startDate
        )
        repository.save(medication)

        repository.logDose(MedicationLog(
            medicationId: medication.id,
            userId: userId,
            scheduledTime: Date(),
            status: .taken
        ))
        repository.logDose(MedicationLog(
            medicationId: medication.id,
            userId: userId,
            scheduledTime: Calendar.current.date(byAdding: .day, value: -2, to: Date())!,
            status: .missed
        ))

        #expect(repository.adherencePercentage(for: medication, days: 30) == 50) // 1 of 2 expected
    }
}
