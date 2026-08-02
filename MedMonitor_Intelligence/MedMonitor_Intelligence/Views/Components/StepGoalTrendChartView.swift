//
//  StepGoalTrendChartView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 30/07/2026.
//
//  Plots recent daily step counts against that day's target, so a user
//  can see progress over time rather than just today's single number.

import SwiftUI
import Charts

struct StepGoalTrendChartView: View {
    let history: [StepGoal]

    private var chronological: [StepGoal] {
        history.sorted { $0.date < $1.date }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Step History")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)

            Chart(chronological) { goal in
                BarMark(
                    x: .value("Date", goal.date, unit: .day),
                    y: .value("Steps", goal.actualSteps)
                )
                .foregroundStyle(goal.isAchieved ? Color(red: 219/255, green: 31/255, blue: 108/255) : Color.white.opacity(0.5))
                .cornerRadius(4)

                RuleMark(
                    x: .value("Date", goal.date, unit: .day),
                    yStart: .value("Goal", goal.targetSteps),
                    yEnd: .value("Goal", goal.targetSteps)
                )
                .lineStyle(StrokeStyle(lineWidth: 2, dash: [4, 3]))
                .foregroundStyle(Color.white.opacity(0.8))
            }
            .frame(height: 180)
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

            HStack(spacing: 16) {
                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color(red: 219/255, green: 31/255, blue: 108/255))
                        .frame(width: 10, height: 10)
                    Text("Goal met")
                }
                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.white.opacity(0.5))
                        .frame(width: 10, height: 10)
                    Text("Below goal")
                }
            }
            .font(.caption2)
            .foregroundColor(.white.opacity(0.8))
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(red: 0/255, green: 94/255, blue: 184/255).opacity(0.5))
        .cornerRadius(20)
    }
}

#Preview {
    StepGoalTrendChartView(history: [
        StepGoal(userId: UUID(), date: .now.addingTimeInterval(-86400 * 4), targetSteps: 7000, actualSteps: 8200, isAchieved: true, confidence: 0.8, adjustmentReason: ""),
        StepGoal(userId: UUID(), date: .now.addingTimeInterval(-86400 * 3), targetSteps: 7700, actualSteps: 6100, isAchieved: false, confidence: 0.8, adjustmentReason: ""),
        StepGoal(userId: UUID(), date: .now.addingTimeInterval(-86400 * 2), targetSteps: 7000, actualSteps: 9000, isAchieved: true, confidence: 0.8, adjustmentReason: ""),
        StepGoal(userId: UUID(), date: .now.addingTimeInterval(-86400 * 1), targetSteps: 7700, actualSteps: 8000, isAchieved: true, confidence: 0.8, adjustmentReason: ""),
        StepGoal(userId: UUID(), date: .now, targetSteps: 8470, actualSteps: 4200, isAchieved: false, confidence: 0.8, adjustmentReason: "")
    ])
    .padding()
    .background(Color.blue)
}
