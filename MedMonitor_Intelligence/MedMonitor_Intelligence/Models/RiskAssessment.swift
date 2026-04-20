//
//  RiskAssessment.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 20/04/2026.
//
//  Stores one CVD risk prediction result.
//  riskScore is a 0-100 percentage from the CoreML model.
//  featureImportance explains which factors drove the score (SHAP-like).
//  Used for temporal risk tracking — one record per day shows trends.

import Foundation

struct RiskAssessment: Identifiable, Codable {
    var id: UUID
    var date: Date
    var riskScore: Double
    var riskLevel: String
    var featureImportance: [String: Double]

    init(id: UUID = UUID(), date: Date = Date(), riskScore: Double, riskLevel: String,
         featureImportance: [String: Double] = [:]) {
        self.id = id
        self.date = date
        self.riskScore = riskScore
        self.riskLevel = riskLevel
        self.featureImportance = featureImportance
    }
}
