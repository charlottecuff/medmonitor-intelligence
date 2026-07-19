//
//  RiskDashboardView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 22/04/2026.
//

import SwiftUI

struct RiskDashboardView: View {
    
    @StateObject var viewModel: RiskPredictionViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            MedMonitorBlurBackground()
                .ignoresSafeArea()

            ScrollView {
            VStack(spacing: 24) {
                // Current Risk Card
                if let risk = viewModel.currentRisk {
                    CurrentRiskCardView(risk: risk)
                    
                    // Top Risk Factors
                    RiskFactorsListView(factors: risk.topRiskFactors, riskLevel: risk.riskLevel)


                    if !viewModel.nearbySymptoms.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Symptoms Logged Nearby")
                                .font(.title2)
                                .fontWeight(.bold)

                            ForEach(viewModel.nearbySymptoms) { symptom in
                                SymptomRowView(symptom: symptom)
                            }
                        }
                    }

                } else {
                    // No prediction yet
                    EmptyStateView()
                }
                
                // Generate Button
                Button(action: {
                    Task {
                        await viewModel.generateRiskPrediction()
                    }
                }) {
                    HStack {
                        if viewModel.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Image(systemName: "heart.text.square.fill")
                           
                            Text("Generate Risk Assessment")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(red: 0.94, green: 0.26, blue: 0.47))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(red: 0.94, green: 0.26, blue: 0.47), lineWidth: 1)
                    )
                    .foregroundColor(Color.white)
                    .cornerRadius(12)
                }
                .disabled(viewModel.isLoading)
                
                // Error Message
                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(8)
                }
                
            }
            .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color(red: 0.3, green: 0.6, blue: 0.95), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("CVD Risk Assessment")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
        }
        .task {
            await viewModel.loadRiskHistory()
        }
        .alert("Success!", isPresented: $viewModel.showSuccess) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Risk assessment generated successfully!")
        }
    }
}


// - Current Risk Card

struct CurrentRiskCardView: View {
    let risk: RiskScore
    
    var body: some View {
        VStack(spacing: 16) {
            // Risk Percentage
            Text("\(Int(risk.riskScore))%")
                .font(.system(size: 72, weight: .bold, design: .rounded))
                .foregroundColor(riskColor)
            
            // Risk Level
            Text(risk.riskLevel.rawValue + " Risk")
                .font(.title2)
                .foregroundColor(.white)
                .fontWeight(.semibold)
            
            // Confidence
            Text("Confidence: \(Int(risk.confidence * 100))%")
                .font(.subheadline)
                .foregroundColor(.white)
            
            // Trend (if available)
            if let trend = risk.trend {
                HStack {
                    Image(systemName: trendIcon)
                    Text(trend.rawValue)
                    if let change = risk.changePercentage {
                        Text("(\(String(format: "%.1f", abs(change)))%)")
                            .foregroundColor(.white)
                            .fontWeight(.bold)
                    }
                }
                .foregroundColor(trendColor)
                .font(.headline)
                .padding(.top, 8)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity)
        .background(riskColorBackground.opacity(0.5))
        .cornerRadius(20)
    }
    
    var riskColor: Color {
        switch risk.riskLevel {
        case .low: return .green
        case .medium: return .yellow
        case .high: return .orange
        case .critical: return .red
        }
    }
    
    var riskColorBackground: Color {
        switch risk.riskLevel {
        case .low: return Color(red: 0/255, green: 66/255, blue: 37/255)
        case .medium: return .yellow
        case .high: return .orange
        case .critical: return .red
        }
    }
    
    var trendIcon: String {
        switch risk.trend {
        case .improving: return "arrow.down.circle.fill"
        case .stable: return "minus.circle.fill"
        case .worsening: return "arrow.up.circle.fill"
        case .none: return "circle.fill"
        }
    }
    
    var trendColor: Color {
        switch risk.trend {
        case .improving: return .green
        case .stable: return .white
        case .worsening: return .red
        case .none: return .white
        }
    }
}


// - Risk Factors List

struct RiskFactorsListView: View {
    let factors: [RiskFactor]
    let riskLevel: RiskLevel

    var riskColorBackground: Color {
        switch riskLevel {
        case .low: return Color(red: 0/255, green: 66/255, blue: 37/255)
        case .medium: return .yellow
        case .high: return .orange
        case .critical: return .red
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Top Contributing Factors")
                .font(.title2)
                .foregroundColor(.white)
                .fontWeight(.bold)
            
            ForEach(factors) { factor in
                VStack(alignment: .leading, spacing: 8) {
                    // Factor name and value
                    HStack {
                        Text(factor.name)
                            .font(.headline)
                        Spacer()
                        Text(String(format: "%.1f", factor.value))
                            .font(.subheadline)
                            .foregroundColor(.white)
                    }
                    
                    // Impact bar
                    GeometryReader { geometry in
                        RoundedRectangle(cornerRadius: 4)
                            .fill(impactColor(factor.impact))
                            .frame(width: geometry.size.width * abs(factor.impact))
                            .frame(height: 8)
                    }
                    .frame(height: 8)
                    
                    // Recommendation
                    Text(factor.recommendation)
                        .font(.caption)
                        .foregroundColor(.white)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding()
                .background(riskBackground(factor.impact).opacity(0.5))
                .cornerRadius(12)
            }
        }
    }

    func impactColor(_ impact: Double) -> Color {
        if impact > 0.2 { return .red }
        if impact > 0.1 { return .orange }
        if impact > 0 { return .yellow }
        return .green
    }

    func riskBackground(_ impact: Double) -> Color {
        if impact > 0.2 {
            return Color(red: 90/255, green: 20/255, blue: 20/255)
        }
        if impact > 0.1 {
            return Color(red: 140/255, green: 70/255, blue: 0/255)
        }
        if impact > 0 {
            return Color(red: 120/255, green: 105/255, blue: 0/255)
        }
        return Color(red: 0/255, green: 66/255, blue: 37/255)
    }
}


//  - Empty State

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            //Image(systemName: "heart.text.square")
                //.font(.system(size: 60))
                //.foregroundColor(.white)
            Image("LogoSymbol")
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 220, maxHeight: 220)
                .padding(.top, 20)
            
            Text("No Risk Assessment Yet")
                .font(.title2)
                .foregroundColor(.white)
                .fontWeight(.semibold)
            
            Text("Tap the button below to generate your cardiovascular risk assessment based on your health data.")
                .font(.subheadline)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding(40)
    }
    
}
