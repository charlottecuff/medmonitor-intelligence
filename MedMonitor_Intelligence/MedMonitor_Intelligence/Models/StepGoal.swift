//
//  StepGoal.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 26/04/2026.
//

import Foundation

// - Step Goal
// Daily step target that adapts based on your behavior
// This is the ML-powered smart goal system
struct StepGoal: Identifiable, Codable {
    let id: UUID
    let userId: UUID
    let date: Date                          // Which day this goal is for
    let targetSteps: Int                    // AI-calculated goal
    var actualSteps: Int                    // How many steps actually walked
    var isAchieved: Bool
    let confidence: Double                  // ML confidence (0-1):
    let adjustmentReason: String            // Why ML picked this number
    var achievedDate: Date?                 // When they hit the goal
    
    // Percentage complete (0-100+, can exceed 100%)
    var progressPercentage: Double {
        guard targetSteps > 0 else { return 0 }
        return (Double(actualSteps) / Double(targetSteps)) * 100
    }
    
    // How many steps over/under target
    var stepsDifference: Int {
        return actualSteps - targetSteps
    }
    
    var isToday: Bool {
        Calendar.current.isDateInToday(date)
    }
    
    init(id: UUID = UUID(), userId: UUID, date: Date, targetSteps: Int,
         actualSteps: Int = 0, isAchieved: Bool = false, confidence: Double,
         adjustmentReason: String, achievedDate: Date? = nil) {
        self.id = id
        self.userId = userId
        self.date = date
        self.targetSteps = targetSteps
        self.actualSteps = actualSteps
        self.isAchieved = isAchieved
        self.confidence = confidence
        self.adjustmentReason = adjustmentReason
        self.achievedDate = achievedDate
    }
}

// - Step Progress
// Real-time tracking of today's step progress
// This updates throughout the day as you walk
// This data is used for the ring that is displayed on the
// StepGoalView
struct StepProgress: Codable {
    let todaySteps: Int
    let goalSteps: Int
    let percentComplete: Double
    let winningStreak: Int                         // Consecutive days hitting goal
    let hourlyBreakdown: [Int]              // Steps per hour (24 elements, index 0 = midnight)
    let lastUpdated: Date                   // When HealthKit last synced
    

    var isGoalMet: Bool {
        return todaySteps >= goalSteps
    }
    
    // Steps remaining
    var stepsRemaining: Int {
        return max(0, goalSteps - todaySteps)
    }
    
    // Most active hour of the day
    var peakActivityHour: Int? {
        guard !hourlyBreakdown.isEmpty else { return nil }
        let maxSteps = hourlyBreakdown.max() ?? 0
        return hourlyBreakdown.firstIndex(of: maxSteps)
    }
    
    // Average steps per active hour (excludes hours with 0 steps)
    var averageStepsPerActiveHour: Double {
        let activeHours = hourlyBreakdown.filter { $0 > 0 }
        guard !activeHours.isEmpty else { return 0 }
        let total = activeHours.reduce(0, +)
        return Double(total) / Double(activeHours.count)
    }
}

// - Goal Adjustment
// Record of why ML changed your goal
// Helps users understand the AI's decision-making
struct GoalAdjustment: Identifiable, Codable {
    let id: UUID
    let userId: UUID
    let date: Date
    let previousGoal: Int
    let newGoal: Int
    let adjustmentPercentage: Double
    let reason: AdjustmentReason
    let factors: [String: Double]           // Contributing factors with weights
    let confidence: Double                  // ML confidence in this adjustment
    
    // readable summary to help the user
    var summary: String {
        let direction = newGoal > previousGoal ? "increased" : "decreased"
        let diff = abs(newGoal - previousGoal)
        return "Goal \(direction) by \(diff) steps: \(reason.explanation)"
    }
    
    init(id: UUID = UUID(), userId: UUID, date: Date = Date(),
         previousGoal: Int, newGoal: Int, reason: AdjustmentReason,
         factors: [String: Double], confidence: Double) {
        self.id = id
        self.userId = userId
        self.date = date
        self.previousGoal = previousGoal
        self.newGoal = newGoal
        self.adjustmentPercentage = ((Double(newGoal) - Double(previousGoal)) / Double(previousGoal)) * 100
        self.reason = reason
        self.factors = factors
        self.confidence = confidence
    }
}

// - Adjustment Reasons
// Why the ML algorithm changed your goal
enum AdjustmentReason: String, Codable, Equatable {
    case highAchievement = "high_achievement"
    case lowAchievement = "low_achievement"
    case increasedConsistency = "increased_consistency"  // Behavior is predictable
    case decreasedConsistency = "decreased_consistency"  // Behavior is unpredictible
    case weekendEffect = "weekend_effect"           // Weekends different from weekdays
    case seasonalChange = "seasonal_change"         // Activity changing with seasons
    case userRequest = "user_request"
    case initialCalibration = "initial_calibration" // First goal
    
    // User-friendly explanation
    var explanation: String {
        switch self {
        case .highAchievement:
            return "You're consistently exceeding your goals! Time to challenge yourself."
        case .lowAchievement:
            return "Let's set a more achievable target to build momentum."
        case .increasedConsistency:
            return "Your activity is becoming more consistent. Great job!"
        case .decreasedConsistency:
            return "Activity has varied recently. Adjusting to match your current rhythm."
        case .weekendEffect:
            return "Accounting for different weekend vs weekday patterns."
        case .seasonalChange:
            return "Your activity patterns are changing with the season."
        case .userRequest:
            return "Adjusted based on your preferences."
        case .initialCalibration:
            return "Starting with a goal based on your recent activity."
        }
    }
    
    
}
