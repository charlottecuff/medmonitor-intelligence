//
//  GoalAdjustmentRepository.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 10/07/2026.
//

import Foundation
import CoreData

final class GoalAdjustmentRepository {
    
    private let persistenceService: PersistenceService
    
    init(persistenceService: PersistenceService) {
        self.persistenceService = persistenceService
    }
    
    // save fuction: — takes a GoalAdjustment, creates a matching GoalAdjustmentEntity, and copies each field across one by one. A couple of small conversions happen here because Core Data is stricter about types than a plain Swift struct
    func save(_ adjustment: GoalAdjustment) {
        let context = persistenceService.viewContext
        let entity = GoalAdjustmentEntity(context: context)
        
        entity.id = adjustment.id
        entity.userId = adjustment.userId
        entity.date = adjustment.date
        entity.previousGoal = Int32(adjustment.previousGoal)
        entity.newGoal = Int32(adjustment.newGoal)
        entity.adjustmentPercentage = adjustment.adjustmentPercentage
        entity.reason = adjustment.reason.rawValue
        entity.confidence = adjustment.confidence
        
        // Core Data can't store a [String: Double] dictionary directly —
        // same trick as RiskAssessmentEntity.featureImportanceJSON: encode
        // it to a JSON string and decode it back on the way out.
        if let jsonData = try? JSONEncoder().encode(adjustment.factors),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            entity.factorsJSON = jsonString
        }
        
        persistenceService.saveContext()
    }
    
    //the private helper doing that reverse conversion: decoding the JSON string back into a dictionary,
    func fetchHistory(for userId: UUID, limit: Int = 30) -> [GoalAdjustment] {
        let context = persistenceService.viewContext
        let request: NSFetchRequest<GoalAdjustmentEntity> = GoalAdjustmentEntity.fetchRequest()
        request.predicate = NSPredicate(format: "userId == %@", userId as CVarArg)
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        request.fetchLimit = limit
        
        guard let entities = try? context.fetch(request) else {
            return []
        }
        return entities.map { mapToAdjustment(entity: $0) }
    }
    
    // this fucntion is a private helper doing that reverse conversion: decoding the JSON string back into a dictionary.
    private func mapToAdjustment(entity: GoalAdjustmentEntity) -> GoalAdjustment {
        var factors: [String: Double] = [:]
        if let jsonString = entity.factorsJSON,
           let jsonData = jsonString.data(using: .utf8),
           let decoded = try? JSONDecoder().decode([String: Double].self, from: jsonData) {
            factors = decoded
        }

        let reason = AdjustmentReason(rawValue: entity.reason ?? "") ?? .initialCalibration

        return GoalAdjustment(
            id: entity.id ?? UUID(),
            userId: entity.userId ?? UUID(),
            date: entity.date ?? Date(),
            previousGoal: Int(entity.previousGoal),
            newGoal: Int(entity.newGoal),
            reason: reason,
            factors: factors,
            confidence: entity.confidence
        )
    }
}

