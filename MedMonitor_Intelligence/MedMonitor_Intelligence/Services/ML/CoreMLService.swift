//
//  CoreMLService.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 22/04/2026.
//

import Foundation
import CoreML

//  - Core ML Service Implementation
final class CoreMLService: MLServiceProtocol {
    
    // The ML model
    private let model: CVDClassifier
    
    // Initialize and load the model
    init() throws {
        // Find model file in my app
        guard let modelURL = Bundle.main.url(
            forResource: "CVDClassifier",
            withExtension: "mlmodelc"
        ) else {
            throw MLServiceError.modelNotFound // throws error if cant find model
        }
        
        // Load model and save it
        do {
            let config = MLModelConfiguration()
            self.model = try CVDClassifier(contentsOf: modelURL, configuration: config)
        } catch {
            throw MLServiceError.modelNotFound
        }
    }
    
    // - Feature Extraction
    private func extractFeatures(from metrics: HealthMetrics) -> (
        age: Double,
        gender: Double,
        systolicBP: Double,
        diastolicBP: Double,
        cholesterol: Double,
        glucose: Double,
        smoke: Double,
        alcohol: Double,
        active: Double,
        bmi: Double
    ) {
        // Age: Use from metrics or default to 45
        let age = metrics.age ?? 45.0
        
        // Gender: Default to male (1.0) if unknown
        let gender = metrics.gender ?? 1.0
        
        // Blood Pressure: Direct from HealthKit
        let systolicBP = metrics.bloodPressureSystolic
        let diastolicBP = metrics.bloodPressureDiastolic
        
        // Cholesterol: Default to "above normal" if unknown
        let cholesterol = metrics.cholesterol ?? 2.0
        
        // Glucose: Default to "normal" if unknown
        let glucose = metrics.glucose ?? 1.0
        
        // Smoking: Default to non-smoker
        let smoke = metrics.smokes ?? 0.0
        
        // Alcohol: Default to no alcohol
        let alcohol = metrics.alcohol ?? 0.0
        
        // Physical Activity: Active if >7000 steps/day
        let active = metrics.steps > 7000 ? 1.0 : 0.0
        
        // BMI: Calculate or default to 25 (normal)
        let bmi = metrics.bmi ?? 25.0
        
        return (
            age: age,
            gender: gender,
            systolicBP: systolicBP,
            diastolicBP: diastolicBP,
            cholesterol: cholesterol,
            glucose: glucose,
            smoke: smoke,
            alcohol: alcohol,
            active: active,
            bmi: bmi
        )
    }
    
    //  - Predict Risk
    func predictRisk(from metrics: HealthMetrics) async throws -> RiskScore {
        //Extract features
        let features = extractFeatures(from: metrics)
        
        //Create MLMultiArray with 10 features
        guard let inputArray = try? MLMultiArray(shape: [10], dataType: .double) else {
            throw MLServiceError.invalidInput
        }
        
        // Fill the array with our 10 features in the correct order
        inputArray[0] = NSNumber(value: features.age)
        inputArray[1] = NSNumber(value: features.gender)
        inputArray[2] = NSNumber(value: features.systolicBP)
        inputArray[3] = NSNumber(value: features.diastolicBP)
        inputArray[4] = NSNumber(value: features.cholesterol)
        inputArray[5] = NSNumber(value: features.glucose)
        inputArray[6] = NSNumber(value: features.smoke)
        inputArray[7] = NSNumber(value: features.alcohol)
        inputArray[8] = NSNumber(value: features.active)
        inputArray[9] = NSNumber(value: features.bmi)
        
        // Create input with the parameter name "float_input"
        // this is what xcode called it when it automatical created a swift class
        let input = CVDClassifierInput(float_input: inputArray)
        
        // Run prediction
        let prediction = try await model.prediction(input: input)
        
        // Extract probability
        // The model outputs a dictionary with class probabilities
        let probability = prediction.classProbability["1"] ?? 0.5
        let riskScore = probability * 100
        
        // Determine risk level
        let riskLevel = determineRiskLevel(score: riskScore)
        
        // Calculate confidence intervals
        let confidenceInterval = calculateConfidenceIntervals(for: probability)
        
        // Explain the prediction - this is very important for a healthcare app as
        // transparency is crucial
        let featureImportance = explainPrediction(for: metrics)
        
        // Generate top 3 risk factors
        let topRiskFactors = generateTopRiskFactors(
            from: featureImportance,
            metrics: metrics
        )
        
        // Create and return RiskScore
        return RiskScore(
            userId: metrics.userId,
            timestamp: Date(),
            riskScore: riskScore,
            riskLevel: riskLevel,
            confidence: 0.85,  // Model-specific confidence
            confidenceInterval: confidenceInterval,
            featureImportance: featureImportance,
            topRiskFactors: topRiskFactors,
            trend: nil,  // Will be calculated by RiskAnalysisService
            changePercentage: nil
        )
    }

    // Determine risk level from score
    private func determineRiskLevel(score: Double) -> RiskLevel {
        switch score {
        case 0..<25:
            return .low
        case 25..<50:
            return .medium
        case 50..<75:
            return .high
        default:
            return .critical
        }
    }
    
    //  - Explainability
    func explainPrediction(for metrics: HealthMetrics) -> [String: Double] {
        let features = extractFeatures(from: metrics)
        
        // Population averages
        let averagelineAge = 53.0
        let averagelineSystolicBP = 128.0
        let averageBMI = 26.0
        
        var importance: [String: Double] = [:]
        
        // Age contribution
        // If patient is 60 and average is 53, deviation is +7
        // Normalize by dividing by typical range (30 years)
        // Multiply by feature weight from training (0.25)
        let ageDiff = (features.age - averagelineAge) / 30.0
        importance["Age"] = ageDiff * 0.25
        
        // Blood Pressure contribution
        let systolicDiff = (features.systolicBP - averagelineSystolicBP) / 40.0
        importance["Systolic BP"] = systolicDiff * 0.30
        
        let diastolicDiff = (features.diastolicBP - 80.0) / 20.0
        importance["Diastolic BP"] = diastolicDiff * 0.20
        
        // BMI contribution
        let bmiDiff = (features.bmi - averageBMI) / 10.0
        importance["BMI"] = bmiDiff * 0.15
        
        // Cholesterol (categorical: 1, 2, or 3)
        let cholDiff = (features.cholesterol - 1.0) / 2.0
        importance["Cholesterol"] = cholDiff * 0.20
        
        // Smoking (binary: 0 or 1)
        importance["Smoking"] = features.smoke * 0.25
        
        // Physical Activity (protective - negative impact)
        importance["Physical Activity"] = features.active * -0.15
        
        return importance
    }

    //  - Top Risk Factors
    private func generateTopRiskFactors(
        from importance: [String: Double],
        metrics: HealthMetrics
    ) -> [RiskFactor] {
        // Sort by absolute impact (biggest contributors)
        let sorted = importance.sorted { abs($0.value) > abs($1.value) }
        
        // Take top 3
        let top3 = sorted.prefix(3)
        
        // Convert to RiskFactor objects
        return top3.map { feature, impact in
            RiskFactor(
                name: feature,
                value: getFeatureValue(feature, from: metrics),
                impact: impact,
                recommendation: getRecommendation(for: feature, impact: impact)
            )
        }
    }

    // Get actual value for display
    private func getFeatureValue(_ feature: String, from metrics: HealthMetrics) -> Double {
        switch feature {
        case "Age":
            return metrics.age ?? 0
        case "Systolic BP":
            return metrics.bloodPressureSystolic
        case "Diastolic BP":
            return metrics.bloodPressureDiastolic
        case "BMI":
            return metrics.bmi ?? 0
        case "Cholesterol":
            return metrics.cholesterol ?? 0
        case "Smoking":
            return metrics.smokes ?? 0
        case "Physical Activity":
            return metrics.steps
        default:
            return 0
        }
    }

    // Generate recommendation based on feature
    private func getRecommendation(for feature: String, impact: Double) -> String {
        switch feature {
        case "Systolic BP" where impact > 0.2:
            return "Your blood pressure is elevated. Consider reducing sodium intake and monitoring daily."
        case "Diastolic BP" where impact > 0.15:
            return "Your diastolic pressure is high. Discuss with your GP about management strategies."
        case "BMI" where impact > 0.15:
            return "Weight management through diet and exercise can significantly reduce CVD risk."
        case "Smoking":
            return "Smoking cessation programs can dramatically improve cardiovascular health. Speak with your GP."
        case "Physical Activity" where impact < 0:
            return "Great! Maintain or increase activity levels. Aim for 10,000 steps daily."
        case "Age":
            return "Age is a non-modifiable risk factor. Focus on controllable factors like BP and activity."
        case "Cholesterol" where impact > 0.15:
            return "Discuss cholesterol management with your GP. Diet changes and statins may help."
        default:
            return "Discuss this risk factor with your healthcare provider for personalized advice."
        }
    }
    
    //  - Confidence Intervals
    func calculateConfidenceIntervals(for prediction: Double) -> ConfidenceInterval {
        // Standard error from your model validation
        // This comes from your train.py evaluation
        let standardError = 0.05
        
        // Z-score for 95% confidence interval
        let zScore = 1.96
        
        // Calculate bounds
        let margin = zScore * standardError
        let lower = max(0, prediction - margin)
        let upper = min(1, prediction + margin)
        
        return ConfidenceInterval(
            lower: lower * 100,  // Convert to percentage
            upper: upper * 100
        )
    }
}
