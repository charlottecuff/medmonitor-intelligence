//
//  SymptomRepository.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 14/07/2026.
//
// SymptonRepositry, logs users health problems

import Foundation
import CoreData

final class SymptomRepository {

    private let persistenceService: PersistenceService

    init(persistenceService: PersistenceService) {
        self.persistenceService = persistenceService
    }
    func save(_ symptom: Symptom) {
        let context = persistenceService.viewContext
        let entity = SymptomEntity(context: context)

        entity.id = symptom.id
        entity.userId = symptom.userId
        entity.timestamp = symptom.timestamp
        entity.type = symptom.type.rawValue
        entity.severity = Int32(symptom.severity)
        entity.note = symptom.note

        persistenceService.saveContext()
    }
    func fetchHistory(for userId: UUID, limit: Int = 50) -> [Symptom] {
        let context = persistenceService.viewContext
        let request: NSFetchRequest<SymptomEntity> = SymptomEntity.fetchRequest()
        request.predicate = NSPredicate(format: "userId == %@", userId as CVarArg)
        request.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: false)]
        request.fetchLimit = limit

        guard let entities = try? context.fetch(request) else {
            return []
        }
        return entities.map { mapToSymptom(entity: $0) }
    }
    func fetchSymptoms(for userId: UUID, from startDate: Date, to endDate: Date) -> [Symptom] {
        let context = persistenceService.viewContext
        let request: NSFetchRequest<SymptomEntity> = SymptomEntity.fetchRequest()
        request.predicate = NSPredicate(
            format: "userId == %@ AND timestamp >= %@ AND timestamp <= %@",
            userId as CVarArg,
            startDate as CVarArg,
            endDate as CVarArg
        )
        request.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: true)]

        guard let entities = try? context.fetch(request) else {
            return []
        }
        return entities.map { mapToSymptom(entity: $0) }
    }
    private func mapToSymptom(entity: SymptomEntity) -> Symptom {
        let type = SymptomType(rawValue: entity.type ?? "") ?? .other

        return Symptom(
            id: entity.id ?? UUID(),
            userId: entity.userId ?? UUID(),
            timestamp: entity.timestamp ?? Date(),
            type: type,
            severity: Int(entity.severity),
            note: entity.note ?? ""
        )
    }
}

