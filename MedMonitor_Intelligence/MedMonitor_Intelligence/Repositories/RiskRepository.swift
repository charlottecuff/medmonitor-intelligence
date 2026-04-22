//
//  RiskRepository.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 20/04/2026.
//
//  Manages CRUD operations for RiskAssessment records.
//  The featureImportance dictionary is stored as a JSON string in Core Data
//  because Core Data does not support Dictionary types natively.
//  Used by the temporal risk tracking feature  and trend charts.

import Foundation
import CoreData

final class RiskRepository {

    private let persistenceService: PersistenceService

    init(persistenceService: PersistenceService) {
        self.persistenceService = persistenceService
    }

    //  - Save
    // Stores a risk assessment result. Encodes featureImportance as JSON.
    func save(assessment: RiskAssessment) {
        let context = persistenceService.viewContext
        let entity = RiskAssessmentEntity(context: context)
        entity.date = assessment.date
        entity.riskScore = assessment.riskScore
        entity.riskLevel = assessment.riskLevel

        // Encode the dictionary to a JSON string for Core Data storage.
        if let jsonData = try? JSONEncoder().encode(assessment.featureImportance),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            entity.featureImportanceJSON = jsonString
        }

        persistenceService.saveContext()
    }

    // - Fetch History
    // Returns risk assessment history sorted by date, most recent first.
    // Used for the risk trend line chart.
    func fetchHistory(limit: Int = 30) -> [RiskAssessment] {
        let context = persistenceService.viewContext
        let request: NSFetchRequest<RiskAssessmentEntity> = RiskAssessmentEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        request.fetchLimit = limit

        guard let entities = try? context.fetch(request) else {
            return []
        }
        return entities.map { mapToAssessment(entity: $0) }
    }

    //  - Fetch Latest
    // Returns the most recent risk assessment, or nil if none exist.
    func fetchLatest() -> RiskAssessment? {
        return fetchHistory(limit: 1).first
    }

    // - Private Mapper
    private func mapToAssessment(entity: RiskAssessmentEntity) -> RiskAssessment {
        // Decode the JSON string back into a dictionary.
        var importance: [String: Double] = [:]
        if let jsonString = entity.featureImportanceJSON,
           let jsonData = jsonString.data(using: .utf8),
           let decoded = try? JSONDecoder().decode([String: Double].self, from: jsonData) {
            importance = decoded
        }

        return RiskAssessment(
            date: entity.date ?? Date(),
            riskScore: entity.riskScore,
            riskLevel: entity.riskLevel ?? "Unknown",
            featureImportance: importance
        )
    }
}
