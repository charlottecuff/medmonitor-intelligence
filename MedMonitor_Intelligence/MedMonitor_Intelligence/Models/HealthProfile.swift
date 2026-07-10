//
//  HealthProfile.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 08/07/2026.
//
//  Allows the user to manually entered health data that HealthKit cannot supply or rarely has
//  (cholesterol, glucose, smoking, alcohol)  (blood pressure,
//  height/weight). Unlike HealthMetrics (a fresh daily HealthKit snapshot),
//  this changes rarely, so it is stored once and edited by the user.

import Foundation

struct HealthProfile: Codable {
    var userId: UUID
    var age: Double
    var gender: Double          // 0 = female, 1 = male
    var height: Double          // centimeters
    var weight: Double          // kilograms
    var cholesterol: Double     // 1 = normal, 2 = above normal, 3 = high
    var glucose: Double         // 1 = normal, 2 = above normal, 3 = high
    var smokes: Double          // 0 = no, 1 = yes
    var alcohol: Double         // 0 = no, 1 = yes
    var manualSystolicBP: Double
    var manualDiastolicBP: Double
    var updatedAt: Date

    var bmi: Double? {
        guard height > 0 else { return nil }
        return weight / pow(height / 100, 2)
    }

    init(
        userId: UUID,
        age: Double = 45,
        gender: Double = 1,
        height: Double = 0,
        weight: Double = 0,
        cholesterol: Double = 1,
        glucose: Double = 1,
        smokes: Double = 0,
        alcohol: Double = 0,
        manualSystolicBP: Double = 0,
        manualDiastolicBP: Double = 0,
        updatedAt: Date = Date()
    ) {
        self.userId = userId
        self.age = age
        self.gender = gender
        self.height = height
        self.weight = weight
        self.cholesterol = cholesterol
        self.glucose = glucose
        self.smokes = smokes
        self.alcohol = alcohol
        self.manualSystolicBP = manualSystolicBP
        self.manualDiastolicBP = manualDiastolicBP
        self.updatedAt = updatedAt
    }
}
