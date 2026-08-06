//
//  MLServiceProtocol.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 22/04/2026.
//

import Foundation

// - ML Service Protocol
// protocol is used here so mock data can be implemneted, and is part of SOLID arictechture
protocol MLServiceProtocol {
    //Generate risk prediction from health metrics
    func predictRisk(from metrics: HealthMetrics) async throws -> RiskScore
    
    // Calculate feature importance (which features contributed)
    func explainPrediction(for metrics: HealthMetrics) -> [String: Double]
    
    // Get confidence intervals using statistics
    func calculateConfidenceIntervals(for prediction: Double) -> ConfidenceInterval
}

// - ML Service Errors
enum MLServiceError: LocalizedError {
    case modelNotFound
    case invalidInput
    case predictionFailed
    
    var errorDescription: String? {
        switch self {
        case .modelNotFound:
            return "CVD prediction model not found in app bundle"
        case .invalidInput:
            return "Invalid health metrics for prediction"
        case .predictionFailed:
            return "Risk prediction failed"
        }
    }
}
