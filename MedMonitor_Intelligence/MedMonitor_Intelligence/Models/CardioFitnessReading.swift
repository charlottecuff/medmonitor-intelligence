//
//  CardioFitnessReading.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 29/07/2026.
//
//  A VO2 Max sample read from HealthKit.
//  Kept as a lightweight struct rather than a Core Data entity.
//  cardio fitness history lives in Apple Health already, so
//  MedMonitor just reads and displays it rather than owning a copy.

import Foundation

struct CardioFitnessReading: Identifiable {
    let id = UUID()
    let date: Date
    let vo2Max: Double // mL/(kg·min)
}

// Age- and sex-adjusted VO2 Max reference values, from measured cardiopulmonary exercise testing data:
// found form a study by (Kaminsky et al, 2015). this helped to make sure cardio fitness readyings where
// corrilated with the users age and sex.
enum CardioFitnessLevel: String {
    case low = "Low"
    case belowAverage = "Below Average"
    case aboveAverage = "Above Average"
    case high = "High"

    private struct Percentiles {
        let p25: Double
        let p50: Double
        let p75: Double
    }

    // gender: 0 = female, 1 = male, matching HealthProfile.gender
    private static func percentiles(age: Double, gender: Double) -> Percentiles {
        let isMale = gender >= 1
        switch age {
        case ..<30:
            return isMale ? Percentiles(p25: 40.1, p50: 48.0, p75: 55.2)
                           : Percentiles(p25: 30.5, p50: 37.6, p75: 44.7)
        case 30..<40:
            return isMale ? Percentiles(p25: 35.9, p50: 42.4, p75: 49.2)
                           : Percentiles(p25: 25.3, p50: 30.2, p75: 36.1)
        case 40..<50:
            return isMale ? Percentiles(p25: 31.9, p50: 37.8, p75: 45.0)
                           : Percentiles(p25: 22.1, p50: 26.7, p75: 32.4)
        case 50..<60:
            return isMale ? Percentiles(p25: 27.1, p50: 32.6, p75: 39.7)
                           : Percentiles(p25: 19.9, p50: 23.4, p75: 27.6)
        case 60..<70:
            return isMale ? Percentiles(p25: 23.7, p50: 28.2, p75: 34.5)
                           : Percentiles(p25: 17.2, p50: 20.0, p75: 23.8)
        default:
            return isMale ? Percentiles(p25: 20.4, p50: 24.4, p75: 30.4)
                           : Percentiles(p25: 15.6, p50: 18.3, p75: 20.8)
        }
    }

    static func classify(vo2Max: Double, age: Double, gender: Double) -> CardioFitnessLevel {
        let bands = percentiles(age: age, gender: gender)
        switch vo2Max {
        case ..<bands.p25: return .low
        case bands.p25..<bands.p50: return .belowAverage
        case bands.p50..<bands.p75: return .aboveAverage
        default: return .high
        }
    }
}
