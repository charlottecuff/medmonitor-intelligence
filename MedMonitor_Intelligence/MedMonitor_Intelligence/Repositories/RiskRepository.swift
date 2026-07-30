//
//  RiskRepository.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 20/04/2026.
//
//  Manages CRUD operations for RiskScore records.
//  The featureImportance dictionary is stored as a JSON string in Core Data
//  because Core Data does not support Dictionary types natively.
//  Used by the temporal risk tracking feature  and trend charts.
//
//  This repository handles saving and fetching the CVD risk assement:

import Foundation
import CoreData

final class RiskRepository {
    
    private let persistenceService: PersistenceService
    
    init(persistenceService: PersistenceService) {
        self.persistenceService = persistenceService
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
            format: "userId == %@ AND date < %@",
            userId as CVarArg,
            date as CVarArg
        )

        // Sort: newest first
        request.sortDescriptors = [
            NSSortDescriptor(key: "date", ascending: false)
        ]
        
        // Get only 1 result
        request.fetchLimit = 1
        
        // Execute query
        let context = persistenceService.viewContext
        let entities = try context.fetch(request)
        
        // Convert to RiskScore model
        guard let entity = entities.first else { return nil }
        return mapToRiskScore(entity: entity)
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
            format: "userId == %@ AND date >= %@ AND date <= %@",
            userId as CVarArg,
            startDate as CVarArg,
            endDate as CVarArg
        )

        // Sort: oldest first
        request.sortDescriptors = [
            NSSortDescriptor(key: "date", ascending: true)
        ]
        
        // Execute
        let context = persistenceService.viewContext
        let entities = try context.fetch(request)
        
        // Convert all to RiskScore
        return entities.compactMap { mapToRiskScore(entity: $0) }
    }
    
    // Save a new risk score
    func save(_ riskScore: RiskScore) async throws {
        let context = persistenceService.viewContext
        
        
        let entity = RiskAssessmentEntity(context: context)

        // Save only the properties that exist in Core Data
        entity.date = riskScore.timestamp
        entity.riskScore = riskScore.riskScore
        entity.riskLevel = riskScore.riskLevel.rawValue
        entity.userId = riskScore.userId

        // Save feature importance as JSON
        if let jsonData = try? JSONEncoder().encode(riskScore.featureImportance) {
            entity.featureImportanceJSON = String(data: jsonData, encoding: .utf8)
        }
        
        // Save
        try context.save()
    }

    // - Private Mapper
    private func mapToRiskScore(entity: RiskAssessmentEntity) -> RiskScore? {
        // Only use properties that exist in Core Data
        guard let date = entity.date,
              let riskLevelString = entity.riskLevel,
              let riskLevel = RiskLevel(rawValue: riskLevelString) else {
            return nil
        }

        // Decode feature importance from JSON
        var featureImportance: [String: Double] = [:]
        if let jsonString = entity.featureImportanceJSON,
           let jsonData = jsonString.data(using: .utf8),
           let decoded = try? JSONDecoder().decode([String: Double].self, from: jsonData) {
            featureImportance = decoded
        }

        // Create RiskScore with available data
        return RiskScore(
            id: UUID(),                      // Generate new UUID
            userId: entity.userId ?? UUID(), // Read the real stored user, if present
            timestamp: date,                 // Use the date from Core Data
            riskScore: entity.riskScore,      // This exists in Core Data
            riskLevel: riskLevel,
            confidence: 0.85,                 // Default confidence
            confidenceInterval: ConfidenceInterval(
                lower: entity.riskScore - 5,
                upper: entity.riskScore + 5
            ),
            featureImportance: featureImportance,
            topRiskFactors: [],
            trend: nil,
            changePercentage: nil
        )
    }
}

