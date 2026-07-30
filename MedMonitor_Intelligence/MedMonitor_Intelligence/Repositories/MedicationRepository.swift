//
//  MedicationRepository.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 15/07/2026.
//

import Foundation
import CoreData

// This repositry is more complicated to others as it contains the
// Medication Adherence Tracking:
// - logDose() = saves one medicationLog
// - fecthLogs() = pulls all logged doses for one medication within a date range
// - adhereancePercentage() = calulates what percentage of doses has this user actually taken over 30 days
// - expectedDoses() = checks and totals the scheduledTime to see how many have passed
//
// There is a four hour grace period (missedDoseGraceHours) - this stops users from being penalised if they forgot to log it at the correct time, but they only have 4 hrs!
//

final class MedicationRepository {
    
    private let persistenceService: PersistenceService
    
    init(persistenceService: PersistenceService) {
        self.persistenceService = persistenceService
    }
    
    func save(_ medication: Medication) {
        let context = persistenceService.viewContext
        let request: NSFetchRequest<MedicationEntity> = MedicationEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", medication.id as CVarArg)
        request.fetchLimit = 1

        let entity = (try? context.fetch(request).first) ?? MedicationEntity(context: context)

        entity.id = medication.id
        entity.userId = medication.userId
        entity.name = medication.name
        entity.dosage = medication.dosage
        entity.isActive = medication.isActive
        entity.startDate = medication.startDate
        entity.notes = medication.notes

        // [DateComponents] can't be stored directly must be encoded to JSON,
        if let jsonData = try? JSONEncoder().encode(medication.scheduledTimes),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            entity.scheduledTimesJSON = jsonString
        }

        persistenceService.saveContext()
    }

    func fetchActive(for userId: UUID) -> [Medication] {
        let context = persistenceService.viewContext
        let request: NSFetchRequest<MedicationEntity> = MedicationEntity.fetchRequest()
        request.predicate = NSPredicate(format: "userId == %@ AND isActive == YES", userId as CVarArg)
        request.sortDescriptors = [NSSortDescriptor(key: "name", ascending: true)]

        guard let entities = try? context.fetch(request) else { return [] }
        return entities.map { mapToMedication(entity: $0) }
    }

    func logDose(_ log: MedicationLog) {
        let context = persistenceService.viewContext
        let entity = MedicationLogEntity(context: context)

        entity.id = log.id
        entity.medicationId = log.medicationId
        entity.userId = log.userId
        entity.scheduledTime = log.scheduledTime
        entity.status = log.status.rawValue
        entity.loggedAt = log.loggedAt

        persistenceService.saveContext()
    }

    func fetchLogs(for medicationId: UUID, from startDate: Date, to endDate: Date) -> [MedicationLog] {
        let context = persistenceService.viewContext
        let request: NSFetchRequest<MedicationLogEntity> = MedicationLogEntity.fetchRequest()
        request.predicate = NSPredicate(
            format: "medicationId == %@ AND scheduledTime >= %@ AND scheduledTime <= %@",
            medicationId as CVarArg,
            startDate as CVarArg,
            endDate as CVarArg
        )
        request.sortDescriptors = [NSSortDescriptor(key: "scheduledTime", ascending: true)]

        guard let entities = try? context.fetch(request) else { return [] }
        return entities.map { mapToLog(entity: $0) }
    }
    // A dose is considered "missed by default" once this much time has
    // passed after its scheduled time with no log entry — this is a
    // deliberately simple retrospective check, not a background job that
    // actively detects missed doses in real time (out of scope for now).
    private let missedDoseGraceHours: Double = 4

    func adherencePercentage(for medication: Medication, days: Int = 30) -> Double {
        let endDate = Date()
        let startDate = Calendar.current.date(byAdding: .day, value: -days, to: endDate)!
        let logs = fetchLogs(for: medication.id, from: startDate, to: endDate)

        let expectedDoseCount = expectedDoses(for: medication, from: startDate, to: endDate)
        guard expectedDoseCount > 0 else { return 0 }

        let takenCount = logs.filter { $0.status == .taken }.count
        return (Double(takenCount) / Double(expectedDoseCount)) * 100
    }

    // Counts how many scheduled doses should have occurred in the window,
    // based on the medication's scheduled times × number of days elapsed —
    // excluding doses still within the 4 hour gracea period and not "missed" yet.
    private func expectedDoses(for medication: Medication, from startDate: Date, to endDate: Date) -> Int {
        let graceySeconds = missedDoseGraceHours * 3600
        let cutoff = Date().addingTimeInterval(-graceySeconds)
        let calendar = Calendar.current

        // Never count days before the medication actually started — a
        // freshly-added medication shouldn't be penalized for the days
        // before it existed.
        let effectiveStart = max(startDate, calendar.startOfDay(for: medication.startDate))

        var count = 0
        var day = effectiveStart

        while day <= endDate {
            for time in medication.scheduledTimes {
                if let doseDate = calendar.date(bySettingHour: time.hour ?? 0, minute: time.minute ?? 0, second: 0, of: day),
                   doseDate <= cutoff {
                    count += 1
                }
            }
            day = calendar.date(byAdding: .day, value: 1, to: day)!
        }

        return count
    }

    private func mapToMedication(entity: MedicationEntity) -> Medication {
        var scheduledTimes: [DateComponents] = []
        if let jsonString = entity.scheduledTimesJSON,
           let jsonData = jsonString.data(using: .utf8),
           let decoded = try? JSONDecoder().decode([DateComponents].self, from: jsonData) {
            scheduledTimes = decoded
        }

        return Medication(
            id: entity.id ?? UUID(),
            userId: entity.userId ?? UUID(),
            name: entity.name ?? "",
            dosage: entity.dosage ?? "",
            scheduledTimes: scheduledTimes,
            isActive: entity.isActive,
            startDate: entity.startDate ?? Date(),
            notes: entity.notes ?? ""
        )
    }

    private func mapToLog(entity: MedicationLogEntity) -> MedicationLog {
        let status = DoseStatus(rawValue: entity.status ?? "") ?? .missed

        return MedicationLog(
            id: entity.id ?? UUID(),
            medicationId: entity.medicationId ?? UUID(),
            userId: entity.userId ?? UUID(),
            scheduledTime: entity.scheduledTime ?? Date(),
            status: status,
            loggedAt: entity.loggedAt ?? Date()
        )
    }
}
