//
//  CardioFitnessReading.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 29/07/2026.
//
//  A single VO2 Max sample read from HealthKit (Apple Watch's "Cardio
//  Fitness" metric). Kept as a lightweight struct rather than a Core Data
//  entity
// — cardio fitness history lives in Apple Health already, so
//  MedMonitor just reads and displays it rather than owning a copy.

import Foundation

struct CardioFitnessReading: Identifiable {
    let id = UUID()
    let date: Date
    let vo2Max: Double // mL/(kg·min)
}

// Apple's published VO2 Max fitness bands (Low / Below Average / Above
// Average / High) are age- and sex-adjusted. This is a simplified,
// unisex approximation good enough for an at-a-glance label
//— not a substitute for Apple's own classification.
enum CardioFitnessLevel: String {
    case low = "Low"
    case belowAverage = "Below Average"
    case aboveAverage = "Above Average"
    case high = "High"

    static func classify(vo2Max: Double) -> CardioFitnessLevel {
        switch vo2Max {
        case ..<28: return .low
        case 28..<38: return .belowAverage
        case 38..<48: return .aboveAverage
        default: return .high
        }
    }
}
