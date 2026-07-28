//
//  RiskTrendChartView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 28/07/2026.
//
//  Plots riskHistory (RiskPredictionViewModel) as a line chart so //users can see the trends
 

import SwiftUI
import Charts

struct RiskTrendChartView: View {
    let history: [RiskScore]

    // Chart data is in chronological order 
  
    private var chronological: [RiskScore] {
        history.sorted { $0.timestamp < $1.timestamp }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Risk Trend")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)

            Chart(chronological) { score in
                LineMark(
                    x: .value("Date", score.timestamp),
                    y: .value("Risk Score", score.riskScore)
                )
                .foregroundStyle(Color(red: 219/255, green: 31/255, blue: 108/255))
                .interpolationMethod(.catmullRom)

                PointMark(
                    x: .value("Date", score.timestamp),
                    y: .value("Risk Score", score.riskScore)
                )
                .foregroundStyle(Color(red: 219/255, green: 31/255, blue: 108/255))
            }
            .frame(height: 180)
            .chartYScale(domain: 0...100)
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                    AxisValueLabel(format: .dateTime.month().day())
                        .foregroundStyle(Color.white.opacity(0.7))
                    AxisGridLine()
                        .foregroundStyle(Color.white.opacity(0.15))
                }
            }
            .chartYAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                        .foregroundStyle(Color.white.opacity(0.7))
                    AxisGridLine()
                        .foregroundStyle(Color.white.opacity(0.15))
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(red: 0/255, green: 94/255, blue: 184/255).opacity(0.5))
        .cornerRadius(20)
    }
}

#Preview {
    RiskTrendChartView(history: [
        RiskScore(
            userId: UUID(), timestamp: .now.addingTimeInterval(-86400 * 6),
            riskScore: 42, riskLevel: .medium, confidence: 0.8,
            confidenceInterval: ConfidenceInterval(lower: 30, upper: 50),
            featureImportance: [:], topRiskFactors: []
        ),
        RiskScore(
            userId: UUID(), timestamp: .now.addingTimeInterval(-86400 * 3),
            riskScore: 38, riskLevel: .medium, confidence: 0.82,
            confidenceInterval: ConfidenceInterval(lower: 28, upper: 46),
            featureImportance: [:], topRiskFactors: []
        ),
        RiskScore(
            userId: UUID(), timestamp: .now,
            riskScore: 30, riskLevel: .low, confidence: 0.85,
            confidenceInterval: ConfidenceInterval(lower: 22, upper: 38),
            featureImportance: [:], topRiskFactors: []
        ),
    ])
    .padding()
    .background(Color.blue)
}
