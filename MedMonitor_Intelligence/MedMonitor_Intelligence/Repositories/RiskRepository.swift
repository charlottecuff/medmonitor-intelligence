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
    
    //  - Temporal Queries - database queries that invole time-based filtering
    // using TIMEDates to fetch risk scores before/after a certain date, or within a date range. 

    
    // Fetch the most recent risk score before a specific date
    func fetchLatestRiskScore(
        for userId: UUID,
        before date: Date
    ) async throws -> RiskScore? {
        // Create fetch request
        let request = RiskAssessmentEntity.fetchRequest()
        
        // Filter: same user, before this date
        request.predicate = NSPredicate(
            format: "userId == %@ AND timestamp < %@",
            userId as CVarArg,
            date as CVarArg
        )
        
        // Sort: newest first
        request.sortDescriptors = [
            NSSortDescriptor(key: "timestamp", ascending: false)
        ]
        
        // Get only 1 result
        request.fetchLimit = 1
        
        // Execute query
        let context = persistenceService.viewContext
        let entities = try context.fetch(request)
        
        // Convert to RiskScore model
        return entities.first?.toRiskScore()
    }
    
    // Fetch risk score history in a date range
    func fetchRiskScores(
        for userId: UUID,
        from startDate: Date,
        to endDate: Date
    ) async throws -> [RiskScore] {
        let request = RiskAssessmentEntity.fetchRequest()
        
        // Filter: same user, in date range
        request.predicate = NSPredicate(
            format: "userId == %@ AND timestamp >= %@ AND timestamp <= %@",
            userId as CVarArg,
            startDate as CVarArg,
            endDate as CVarArg
        )
        
        // Sort: oldest first 
        request.sortDescriptors = [
            NSSortDescriptor(key: "timestamp", ascending: true)
        ]
        
        // Execute
        let context = persistenceService.viewContext
        let entities = try context.fetch(request)
        
        // Convert all to RiskScore
        return entities.compactMap { $0.toRiskScore() }
    }
    
    // Save a new risk score
    func save(_ riskScore: RiskScore) async throws {
        let context = persistenceService.viewContext
        
        
        let entity = RiskAssessmentEntity(context: context)
        
        // Save only the properties that exist in Core Data
        entity.date = riskScore.timestamp
        entity.riskScore = riskScore.riskScore
        entity.riskLevel = riskScore.riskLevel.rawValue
        
        // Save feature importance as JSON
        if let jsonData = try? JSONEncoder().encode(riskScore.featureImportance) {
            entity.featureImportanceJSON = String(data: jsonData, encoding: .utf8)
        }
        
        // Save
        try context.save()
    }
    
}

//  - Entity to Model Conversion
extension RiskAssessmentEntity {
    func toRiskScore() -> RiskScore? {
        // Only use properties that exist in Core Data
        guard let date = date,
              let riskLevelString = riskLevel,
              let riskLevel = RiskLevel(rawValue: riskLevelString) else {
            return nil
        }
        
        // Decode feature importance from JSON
        var featureImportance: [String: Double] = [:]
        if let jsonString = featureImportanceJSON,
           let jsonData = jsonString.data(using: .utf8),
           let decoded = try? JSONDecoder().decode([String: Double].self, from: jsonData) {
            featureImportance = decoded
        }
        
        // Create RiskScore with available data
        return RiskScore(
            id: UUID(),              // Generate new UUID
            userId: UUID(),          // Generate new UUID (you'll fix this later)
            timestamp: date,         // Use the date from Core Data
            riskScore: riskScore,    // This exists in Core Data
            riskLevel: riskLevel,
            confidence: 0.85,        // Default confidence
            confidenceInterval: ConfidenceInterval(
                lower: riskScore - 5,
                upper: riskScore + 5
            ),
            featureImportance: featureImportance,
            topRiskFactors: [],
            trend: nil,
            changePercentage: nil
        )
    }
}

