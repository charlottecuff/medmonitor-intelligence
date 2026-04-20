//
//  HealthMetrics.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 19/04/2026.
//
//  A single day's health data snapshot.
//  Steps and heart rate are fetched from HealthKit.
//  Blood pressure is manually entered by the user.
//  Used by the risk scoring engine on Day 2 as input features.

import Foundation

struct HealthMetrics: Identifiable, Codable {
    var id: UUID
    var date: Date
    var steps: Double
    var heartRate: Double
    var hearRateVariability: Double
    var oxygenSaturation: Double
    var restingHeartRate: Double
    var bloodPressureSystolic: Double
    var bloodPressureDiastolic: Double
    var walkingHeartRate: Double
    var walkingAndRunningDistance: Double

    init(id: UUID = UUID(), date: Date = Date(), steps: Double = 0, heartRate: Double = 0, hearRateVariability: Double = 0, oxygenSaturation: Double = 0,
         restingHeartRate: Double = 0, walkingHeartRate: Double = 0, walkingAndRunningDistance: Double = 0,
         bloodPressureSystolic: Double = 0, bloodPressureDiastolic: Double = 0) {
        self.id = id
        self.date = date
        self.steps = steps
        self.heartRate = heartRate
        self.hearRateVariability = hearRateVariability
        self.oxygenSaturation = oxygenSaturation
        self.restingHeartRate = restingHeartRate
        self.walkingHeartRate = walkingHeartRate
        self.walkingAndRunningDistance = walkingAndRunningDistance
        self.bloodPressureSystolic = bloodPressureSystolic
        self.bloodPressureDiastolic = bloodPressureDiastolic
    }
}
