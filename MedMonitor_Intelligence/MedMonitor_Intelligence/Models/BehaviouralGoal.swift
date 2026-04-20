//
//  BehavioralGoal.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 20/04/2026.
//
//  Tracks a personalised health goal (e.g. daily steps, heart rate target).
//  targetValue is set by the adaptive ML algorithm, not a static number.
//  streakDays tracks consecutive days the goal was met, used for gamification.

import Foundation

struct BehavioralGoal: Identifiable, Codable {
    var id: UUID
    var type: String
    var targetValue: Double
    var currentValue: Double
    var streakDays: Int

    init(id: UUID = UUID(), type: String, targetValue: Double, currentValue: Double = 0, streakDays: Int = 0) {
        self.id = id
        self.type = type
        self.targetValue = targetValue
        self.currentValue = currentValue
        self.streakDays = streakDays
    }
}
