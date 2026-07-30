//
//  CardioFitnessTrendChartView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 29/07/2026.
//
//  Styled after Apple Health's own "Cardio Fitness" chart: an "Average
//  Level" headline, a monthly-averaged line, and a level/duration pill
//  underneath — rather than the dashboard-card look used elsewhere in
//  the app, since this screen is meant to read like the Health app data
//  it's sourced from.

import SwiftUI
import Charts

struct CardioFitnessTrendChartView: View {
    let monthlyAverages: [CardioFitnessReading]
    let averageLevel: CardioFitnessLevel?
    let levelDurationInMonths: Int
    let dateRangeDescription: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 2) {
                Text("AVERAGE LEVEL")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white.opacity(0.7))
                Text(averageLevel?.rawValue ?? "—")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                if let dateRangeDescription {
                    Text(dateRangeDescription)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }
            }

            Chart(monthlyAverages) { reading in
                LineMark(
                    x: .value("Month", reading.date, unit: .month),
                    y: .value("VO2 Max", reading.vo2Max)
                )
                .foregroundStyle(Color(red: 219/255, green: 31/255, blue: 108/255))
                .interpolationMethod(.catmullRom)

                PointMark(
                    x: .value("Month", reading.date, unit: .month),
                    y: .value("VO2 Max", reading.vo2Max)
                )
                .foregroundStyle(Color(red: 219/255, green: 31/255, blue: 108/255))
            }
            .frame(height: 200)
            .chartXAxis {
                AxisMarks(values: .stride(by: .month)) { _ in
                    AxisValueLabel(format: .dateTime.month(.narrow))
                        .foregroundStyle(Color.white.opacity(0.7))
                    AxisGridLine()
                        .foregroundStyle(Color.white.opacity(0.15))
                }
            }
            .chartYAxis {
                AxisMarks(position: .trailing) { _ in
                    AxisValueLabel()
                        .foregroundStyle(Color.white.opacity(0.7))
                    AxisGridLine()
                        .foregroundStyle(Color.white.opacity(0.15))
                }
            }

            if let averageLevel, levelDurationInMonths > 0 {
                HStack {
                    Text(averageLevel.rawValue)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                    Spacer()
                    Text("\(levelDurationInMonths) month\(levelDurationInMonths == 1 ? "" : "s")")
                        .foregroundColor(.white.opacity(0.7))
                }
                .font(.subheadline)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.white.opacity(0.12))
                .clipShape(Capsule())
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(red: 0/255, green: 94/255, blue: 184/255).opacity(0.5))
        .cornerRadius(20)
    }
}

#Preview {
    CardioFitnessTrendChartView(
        monthlyAverages: [
            CardioFitnessReading(date: .now.addingTimeInterval(-86400 * 210), vo2Max: 32),
            CardioFitnessReading(date: .now.addingTimeInterval(-86400 * 150), vo2Max: 29),
            CardioFitnessReading(date: .now.addingTimeInterval(-86400 * 90), vo2Max: 26),
            CardioFitnessReading(date: .now.addingTimeInterval(-86400 * 30), vo2Max: 30),
            CardioFitnessReading(date: .now, vo2Max: 31)
        ],
        averageLevel: .high,
        levelDurationInMonths: 7,
        dateRangeDescription: "Aug 2025 – Jul 2026"
    )
    .padding()
    .background(Color.blue)
}
