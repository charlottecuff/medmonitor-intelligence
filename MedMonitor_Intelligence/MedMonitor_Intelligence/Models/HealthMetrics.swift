//
//  HealthMetrics.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 19/04/2026.
//
//  A single day's health data snapshot.
//  Steps and heart rate are fetched from HealthKit.
//  Blood pressure is manually entered by the user.
//  Used by the risk scoring engine.

import Foundation

struct HealthMetrics: Identifiable, Codable {
    var id: UUID
    var date: Date
    var steps: Double
    var heartRate: Double
    var heartRateVariability: Double
    var oxygenSaturation: Double
    var restingHeartRate: Double
    var bloodPressureSystolic: Double
    var bloodPressureDiastolic: Double
    var walkingHeartRateAverage: Double
    var walkingAndRunningDistance: Double
    var userId: UUID = UUID()
    var age: Double?           // Years old
    var gender: Double?        // 0=female, 1=male
    var height: Double?        // Centimeters
    var weight: Double?        // Kilograms
    var cholesterol: Double?   // 1=normal, 2=above normal, 3=high
    var glucose: Double?       // 1=normal, 2=above normal, 3=high
    var smokes: Double?        // 0=no, 1=yes
    var alcohol: Double?       // 0=no, 1=yes
    
    var bmi: Double? {
        guard let height = height, let weight = weight, height > 0 else {
            return nil
        }
        return weight / pow(height / 100, 2)  // BMI formula
    }

    init(id: UUID = UUID(), date: Date = Date(), steps: Double = 0, heartRate: Double = 0, hearRateVariability: Double = 0, oxygenSaturation: Double = 0,
         restingHeartRate: Double = 0, walkingHeartRateAverage: Double = 0, walkingAndRunningDistance: Double = 0,
         bloodPressureSystolic: Double = 0, bloodPressureDiastolic: Double = 0) {
        self.id = id
        self.date = date
        self.steps = steps
        self.heartRate = heartRate
        self.heartRateVariability = hearRateVariability
        self.oxygenSaturation = oxygenSaturation
        self.restingHeartRate = restingHeartRate
        self.walkingHeartRateAverage = walkingHeartRateAverage
        self.walkingAndRunningDistance = walkingAndRunningDistance
        self.bloodPressureSystolic = bloodPressureSystolic
        self.bloodPressureDiastolic = bloodPressureDiastolic
    }
}
