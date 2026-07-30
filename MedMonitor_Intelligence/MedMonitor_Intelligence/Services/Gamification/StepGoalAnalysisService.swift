//
//  StepGoalAnalysisService.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 10/07/2026.
//

// This service calcualtes and creates personalised step goals following a set of rules:
// - default starting goal = 7,000 for new users set by public-health guidlines
// - then next day checks if achived and starts a streak
//      - if the streak = +days then the goal increases by ten 10%
// - if not then then goal is rejused by 10%


import Foundation

final class StepGoalAnalysisService {
    
    // Rule thresholds — documented here so they're easy to justify/cite
    private let defaultStartingGoal = 7000   // Common public-health baseline step recommendation
    private let streakThreshold = 3          // Consecutive days required before adjusting
    private let adjustmentFactor = 0.10      // 10% step up/down per adjustment
    private let minimumGoal = 3000           // Floor — never push someone below this
    private let maximumGoal = 20000          // Ceiling — avoid unrealistic targets
    
    // using the users history decide today's target.
    func calculateGoal(for userId: UUID, history: [StepGoal]) -> (targetSteps: Int, adjustment: GoalAdjustment?) {
        guard let mostRecent = history.first else {
            // No history at all — this is the very first goal for this user
            let adjustment = GoalAdjustment(
                userId: userId,
                previousGoal: 0,
                newGoal: defaultStartingGoal,
                reason: .initialCalibration,
                factors: [:],
                confidence: 0.5
            )
            return (defaultStartingGoal, adjustment)
        }

        let currentGoal = mostRecent.targetSteps
        let achievedStreak = countStreak(history: history, achieved: true)
        let missedStreak = countStreak(history: history, achieved: false)

        if achievedStreak >= streakThreshold {
            let newGoal = min(maximumGoal, Int(Double(currentGoal) * (1 + adjustmentFactor)))
            let adjustment = GoalAdjustment(
                userId: userId,
                previousGoal: currentGoal,
                newGoal: newGoal,
                reason: .highAchievement,
                factors: ["achievedStreak": Double(achievedStreak)],
                confidence: 0.8
            )
            return (newGoal, adjustment)
        }

        if missedStreak >= streakThreshold {
            let newGoal = max(minimumGoal, Int(Double(currentGoal) * (1 - adjustmentFactor)))
            let adjustment = GoalAdjustment(
                userId: userId,
                previousGoal: currentGoal,
                newGoal: newGoal,
                reason: .lowAchievement,
                factors: ["missedStreak": Double(missedStreak)],
                confidence: 0.7
            )
            return (newGoal, adjustment)
        }

        // Neither streak threshold met — keep the same target, no adjustment
        return (currentGoal, nil)
    }

    // streak counter helper
    private func countStreak(history: [StepGoal], achieved: Bool) -> Int {
        var streak = 0
        for goal in history {
            if goal.isAchieved == achieved {
                streak += 1
            } else {
                break
            }
        }
        return streak
    }
}
