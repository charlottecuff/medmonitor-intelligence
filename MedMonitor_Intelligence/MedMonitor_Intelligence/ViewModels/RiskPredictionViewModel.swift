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
    @Published var nearbySymptoms: [Symptom] = []


    
    //  - Dependencies
    private let mlService: MLServiceProtocol
    private let riskAnalysisService: RiskAnalysisService
    private let healthRepository: HealthRepository
    private let riskRepository: RiskRepository
    private let healthProfileRepository: HealthProfileRepository
    private let authService: AuthServiceProtocol
    private let symptomRepository: SymptomRepository
    private let correlationService: SymptomRiskCorrelationService

    // - Initialization
    init(
        mlService: MLServiceProtocol,
        riskAnalysisService: RiskAnalysisService,
        healthRepository: HealthRepository,
        riskRepository: RiskRepository,
        healthProfileRepository: HealthProfileRepository,
        authService: AuthServiceProtocol,
        symptomRepository: SymptomRepository,
        correlationService: SymptomRiskCorrelationService
    ) {
        self.mlService = mlService
        self.riskAnalysisService = riskAnalysisService
        self.healthRepository = healthRepository
        self.riskRepository = riskRepository
        self.healthProfileRepository = healthProfileRepository
        self.authService = authService
        self.symptomRepository = symptomRepository
        self.correlationService = correlationService
    }
    
    // - Generate Risk Prediction
    func generateRiskPrediction() async {
        print(" Starting risk prediction...")
        isLoading = true
        errorMessage = nil
        showSuccess = false
        
        do {
            // Step 1: Make sure HealthKit read access has actually been
            // granted. Without this, every query below comes back as
            // HKError.errorNoData regardless of whether data exists —
            // HealthKit deliberately can't tell us "denied" from "no data".
            try? await healthRepository.requestPermissions()

            // Step 2: Fetch today's health metrics
            print(" Fetching health metrics...")
            var metrics = try await healthRepository.fetchTodayMetrics()

            // Attach the real signed-in user, and overlay manually-entered
            // profile data  BP falls back to the
            // manual value if HealthKit returned nothing).
            if let userId = authService.currentUserId() {
                metrics.userId = userId
                print("Signed-in userId: \(userId)")

                if let profile = healthProfileRepository.fetch(for: userId) {
                    print("Health Profile found: age=\(profile.age), cholesterol=\(profile.cholesterol)")
                    metrics.age = profile.age
                    metrics.gender = profile.gender
                    metrics.cholesterol = profile.cholesterol
                    metrics.glucose = profile.glucose
                    metrics.smokes = profile.smokes
                    metrics.alcohol = profile.alcohol
                    metrics.height = profile.height
                    metrics.weight = profile.weight

                    if metrics.bloodPressureSystolic == 0 {
                        metrics.bloodPressureSystolic = profile.manualSystolicBP
                    }
                    if metrics.bloodPressureDiastolic == 0 {
                        metrics.bloodPressureDiastolic = profile.manualDiastolicBP
                    }
                } else {
                    print("No Health Profile found for this userId — prediction will use CoreMLService's built-in defaults.")
                }
            }

            // If neither HealthKit nor a saved profile provided blood pressure,
            // fall back to the training population's average rather than 0 —
            // a literal 0 is a physiologically impossible reading, and would
            // put the scaled input wildly outside anything the model was
            // trained on. The population mean is the training-neutral value:
            // it contributes zero deviation once standardized.
            if metrics.bloodPressureSystolic == 0 {
                metrics.bloodPressureSystolic = 126.67
            }
            if metrics.bloodPressureDiastolic == 0 {
                metrics.bloodPressureDiastolic = 81.30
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
            let recentSymptoms = symptomRepository.fetchHistory(for: riskScore.userId, limit: 200)
            nearbySymptoms = correlationService.nearbySymptoms(for: riskScore, in: recentSymptoms)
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
