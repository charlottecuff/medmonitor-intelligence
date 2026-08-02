//
//  DailyStepReading.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 02/08/2026.
//
//  A single day's total step count read directly from Apple Health —
//  distinct from StepGoal, which only exists for days the app itself was
//  open and generated a goal. This is the full Apple Health history,
//  independent of app usage.

import Foundation

struct DailyStepReading: Identifiable {
    let id = UUID()
    let date: Date
    let steps: Double
}
