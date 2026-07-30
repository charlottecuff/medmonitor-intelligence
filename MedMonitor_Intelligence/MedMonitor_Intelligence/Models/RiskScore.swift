//
//  RiskScore.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 22/04/2026.
//

import Foundation

//  - Main Risk Score Model
// identifiable allows it to be used in lists
// codable allows it to be stored in databases 
struct RiskScore: Identifiable, Codable {
    // the core identity - who the risk assement belongs to
    var id: UUID = UUID()
    var userId: UUID
    var timestamp: Date
    
    // Prediction outputs - the result from the ML Model running:
    var riskScore: Double          // 0-100 percentage
    var riskLevel: RiskLevel       // Low/Medium/High/Critical
    var confidence: Double         // 0-1 model confidence
    var confidenceInterval: ConfidenceInterval
    
    // Explainability -
    var featureImportance: [String: Double]  // Which features matter
    var topRiskFactors: [RiskFactor]         // Top 3 contributors
    
    // Temporal tracking
    var trend: RiskTrend?          // Improving/Stable/Worsening
    var changePercentage: Double?  // % change from last assessment
}

// - Risk Level Enum
enum RiskLevel: String, Codable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case critical = "Critical"
}

// - Confidence Interval
struct ConfidenceInterval: Codable {
    var lower: Double  // Lower bound
    var upper: Double  // Upper bound
}

// - Risk Factor (individual contributor)
struct RiskFactor: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String           // "Systolic Blood Pressure"
    var value: Double          // Actual value (e.g., 165)
    var impact: Double         // -1 to +1 (negative = good)
    var recommendation: String // "Reduce sodium intake"
}

//  - Risk Trend
enum RiskTrend: String, Codable {
    case improving = "Improving"
    case stable = "Stable"
    case worsening = "Worsening"
}
