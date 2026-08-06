//
//  RiskAnalysisService.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 22/04/2026.
//

import Foundation

// - Risk Analysis Service:
//  service class that turns raw risk scores into trend insights, backed by a RiskRepository.
//         - calculateTrend: compares a new RiskScore against the user's previous one,
//  computes the absolute and percentage change, and classifies it as
//  .stable (change under 5%), .improving, or .worsening, returning an updated RiskScore with that trend attached.
//         - getRiskHistory: fetches a user's risk scores over a rolling window (default 30 days), intended for chart data.

//
final class RiskAnalysisService {
    
    private let riskRepository: RiskRepository
    
    init(riskRepository: RiskRepository) {
        self.riskRepository = riskRepository
    }
    
    //  - Trend Calculation
    //Calculate trend by comparing with previous assessment
    func calculateTrend(current: RiskScore) async -> RiskScore {
        // Fetch previous assessment
        guard let previous = try? await riskRepository.fetchLatestRiskScore(
            for: current.userId,
            before: current.timestamp
        ) else {
            // No previous assessment - this is the first one
            print("No previous risk score found. This is the first assessment.")
            return current
        }
        
        // Calculate change
        let change = current.riskScore - previous.riskScore
        
        // Calculate percentage change
        let changePercentage = (change / previous.riskScore) * 100
        
        // Determine trend
        let trend: RiskTrend
        if abs(change) < 5 {
            trend = .stable
        } else if change < 0 {
            trend = .improving
        } else {
            trend = .worsening
        }
        
        // Log for debugging
        print("Previous risk: \(previous.riskScore)%")
        print("Current risk: \(current.riskScore)%")
        print("Change: \(change)% (\(changePercentage)%)")
        print("Trend: \(trend.rawValue)")
        
        // Update current risk score with trend info
        var updated = current
        updated.trend = trend
        updated.changePercentage = changePercentage
        
        return updated
    }
    
    //  - Risk History
    // Get risk history for charts
    func getRiskHistory(
        for userId: UUID,
        days: Int = 30
    ) async throws -> [RiskScore] {
        let endDate = Date()
        let startDate = Calendar.current.date(
            byAdding: .day,
            value: -days,
            to: endDate
        )!
        
        return try await riskRepository.fetchRiskScores(
            for: userId,
            from: startDate,
            to: endDate
        )
    }
}
