//
//  StepsHistoryChartView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 02/08/2026.
//
//  A single steps chart with a time-range toggle, replacing what used to
//  be two separate chart cards (14-day app history and a year of Apple
//  Health history) shown stacked on the same screen. 
//  Mirrors the segmented time-range pattern Apple's own Health app uses.

import SwiftUI
import Charts

struct StepsHistoryChartView: View {
    let stepGoalHistory: [StepGoal]
    let appleHealthHistory: [DailyStepReading]

    private enum Range: String, CaseIterable {
        case recent = "14 Days"
        case year = "Year"
    }

    @State private var selectedRange: Range = .recent

    private var chronologicalStepGoals: [StepGoal] {
        stepGoalHistory.sorted { $0.date < $1.date }
    }

    private var monthlyAppleHealthAverages: [DailyStepReading] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: appleHealthHistory) { reading in
            calendar.dateComponents([.year, .month], from: reading.date)
        }
        return grouped.compactMap { components, readings in
            guard let monthStart = calendar.date(from: components) else { return nil }
            let average = readings.map(\.steps).reduce(0, +) / Double(readings.count)
            return DailyStepReading(date: monthStart, steps: average)
        }
        .sorted { $0.date < $1.date }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Step History")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)

            Picker("Range", selection: $selectedRange) {
                ForEach(Range.allCases, id: \.self) { range in
                    Text(range.rawValue).tag(range)
                }
            }
            .pickerStyle(.segmented)

            switch selectedRange {
            case .recent:
                recentChart
                legend
            case .year:
                yearChart
                Text("Monthly average, from your full Apple Health history")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.6))
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(red: 0/255, green: 94/255, blue: 184/255).opacity(0.5))
        .cornerRadius(20)
    }

    private var recentChart: some View {
        Chart(chronologicalStepGoals) { goal in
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
    }

    private var yearChart: some View {
        Chart(monthlyAppleHealthAverages) { reading in
            LineMark(
                x: .value("Month", reading.date, unit: .month),
                y: .value("Steps", reading.steps)
            )
            .foregroundStyle(Color(red: 219/255, green: 31/255, blue: 108/255))
            .interpolationMethod(.catmullRom)

            PointMark(
                x: .value("Month", reading.date, unit: .month),
                y: .value("Steps", reading.steps)
            )
            .foregroundStyle(Color(red: 219/255, green: 31/255, blue: 108/255))
        }
        .frame(height: 180)
        .chartXAxis {
            AxisMarks(values: .stride(by: .month)) { _ in
                AxisValueLabel(format: .dateTime.month(.narrow))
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

    private var legend: some View {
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
}

#Preview {
    StepsHistoryChartView(
        stepGoalHistory: [
            StepGoal(userId: UUID(), date: .now.addingTimeInterval(-86400 * 4), targetSteps: 7000, actualSteps: 8200, isAchieved: true, confidence: 0.8, adjustmentReason: ""),
            StepGoal(userId: UUID(), date: .now.addingTimeInterval(-86400 * 3), targetSteps: 7700, actualSteps: 6100, isAchieved: false, confidence: 0.8, adjustmentReason: ""),
            StepGoal(userId: UUID(), date: .now, targetSteps: 8470, actualSteps: 4200, isAchieved: false, confidence: 0.8, adjustmentReason: "")
        ],
        appleHealthHistory: [
            DailyStepReading(date: .now.addingTimeInterval(-86400 * 300), steps: 8500),
            DailyStepReading(date: .now.addingTimeInterval(-86400 * 100), steps: 3100),
            DailyStepReading(date: .now, steps: 5400)
        ]
    )
    .padding()
    .background(Color.blue)
}
