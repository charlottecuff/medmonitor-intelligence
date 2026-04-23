//
//  RiskPredictionViewModel.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 22/04/2026.
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class RiskPredictionViewModel: ObservableObject {
    
    //  - Published Properties (UI State)
    @Published var currentRisk: RiskScore?
    @Published var riskHistory: [RiskScore] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showSuccess: Bool = false
    
    //  - Dependencies
    private let mlService: MLServiceProtocol
    private let riskAnalysisService: RiskAnalysisService
    private let healthRepository: HealthRepository
    private let riskRepository: RiskRepository
    
    // - Initialization
    init(
        mlService: MLServiceProtocol,
        riskAnalysisService: RiskAnalysisService,
        healthRepository: HealthRepository,
        riskRepository: RiskRepository
    ) {
        self.mlService = mlService
        self.riskAnalysisService = riskAnalysisService
        self.healthRepository = healthRepository
        self.riskRepository = riskRepository
    }
    
    // - Generate Risk Prediction
    func generateRiskPrediction() async {
        print(" Starting risk prediction...")
        isLoading = true
        errorMessage = nil
        showSuccess = false
        
        do {
            // Step 1: Fetch today's health metrics
            print(" Fetching health metrics...")
            guard let metrics = try await healthRepository.fetchTodayMetrics() else {
                errorMessage = "No health data available. Please ensure HealthKit permissions are granted and data exists."
                isLoading = false
                return
            }
            
            print("Health metrics fetched:")
            print("  - Steps: \(metrics.steps)")
            print("  - Systolic BP: \(metrics.bloodPressureSystolic)")
            print("  - Diastolic BP: \(metrics.bloodPressureDiastolic)")
            
            // Step 2: Generate ML prediction
            print(" Running ML prediction...")
            var riskScore = try await mlService.predictRisk(from: metrics)
            print("Prediction complete: \(riskScore.riskScore)% risk")
            
            // Step 3: Calculate trend
            print("Calculating trend...")
            riskScore = await riskAnalysisService.calculateTrend(current: riskScore)
            
            // Step 4: Save to database
            print("Saving to database...")
            try await riskRepository.save(riskScore)
            
            // Step 5: Update UI
            currentRisk = riskScore
            showSuccess = true
            
            print(" Risk prediction complete!")
            print("  - Risk Score: \(riskScore.riskScore)%")
            print("  - Risk Level: \(riskScore.riskLevel.rawValue)")
            if let trend = riskScore.trend {
                print("  - Trend: \(trend.rawValue)")
            }
            
            // Step 6: Refresh history
            await loadRiskHistory()
            
        } catch {
            print(" Error: \(error.localizedDescription)")
            errorMessage = "Failed to generate prediction: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    //  - Load Risk History
    func loadRiskHistory() async {
        guard let userId = currentRisk?.userId else {
            print(" No current risk to load history for")
            return
        }
        
        do {
            print(" Loading risk history...")
            riskHistory = try await riskAnalysisService.getRiskHistory(
                for: userId,
                days: 30
            )
            print(" Loaded \(riskHistory.count) historical risk scores")
        } catch {
            print(" Failed to load history: \(error.localizedDescription)")
        }
    }
}
