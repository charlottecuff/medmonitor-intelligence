//
//  StepGoalAnalysisServiceTests.swift
//  MedMonitor_IntelligenceTests
//
//  Created by Charlotte on 11/07/2026.
//
//  Unit tests for the rule-based step goal adjustment engine.
//  StepGoalAnalysisService has no dependencies of its own (no Core Data,
//  no HealthKit) it's pure logic operating on data handed to it, which
//  is exactly what makes it straightforward to test in isolation.

import Testing
import Foundation
@testable import MedMonitor_Intelligence

struct StepGoalAnalysisServiceTests {

    let service = StepGoalAnalysisService()
    let testUserId = UUID()

    // Builds a fake history entry for a given number of days ago.
    private func makeGoal(daysAgo: Int, targetSteps: Int, isAchieved: Bool) -> StepGoal {
        let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date())!
        return StepGoal(
            userId: testUserId,
            date: date,
            targetSteps: targetSteps,
            isAchieved: isAchieved,
            confidence: 0.7,
            adjustmentReason: ""
        )
    }

    @Test func firstEverGoalUsesDefaultStartingGoal() {
        let (target, adjustment) = service.calculateGoal(for: testUserId, history: [])

        #expect(target == 7000)
        #expect(adjustment != nil)
        #expect(adjustment?.reason == .initialCalibration)
        #expect(adjustment?.previousGoal == 0)
        #expect(adjustment?.newGoal == 7000)
    }

    @Test func threeDayAchievedStreakIncreasesGoalByTenPercent() {
        // Most recent history first, matching fetchHistory's sort order
        let history = [
            makeGoal(daysAgo: 1, targetSteps: 7000, isAchieved: true),
            makeGoal(daysAgo: 2, targetSteps: 7000, isAchieved: true),
            makeGoal(daysAgo: 3, targetSteps: 7000, isAchieved: true)
        ]

        let (target, adjustment) = service.calculateGoal(for: testUserId, history: history)

        #expect(target == 7700) // 7000 * 1.10
        #expect(adjustment?.reason == .highAchievement)
        #expect(adjustment?.previousGoal == 7000)
        #expect(adjustment?.newGoal == 7700)
    }

    @Test func threeDayMissedStreakDecreasesGoalByTenPercent() {
        let history = [
            makeGoal(daysAgo: 1, targetSteps: 7000, isAchieved: false),
            makeGoal(daysAgo: 2, targetSteps: 7000, isAchieved: false),
            makeGoal(daysAgo: 3, targetSteps: 7000, isAchieved: false)
        ]

        let (target, adjustment) = service.calculateGoal(for: testUserId, history: history)

        #expect(target == 6300) // 7000 * 0.90
        #expect(adjustment?.reason == .lowAchievement)
    }

    @Test func mixedRecentHistoryMakesNoAdjustment() {
        // Streak broken — most recent day didn't match the two before it
        let history = [
            makeGoal(daysAgo: 1, targetSteps: 7000, isAchieved: false),
            makeGoal(daysAgo: 2, targetSteps: 7000, isAchieved: true),
            makeGoal(daysAgo: 3, targetSteps: 7000, isAchieved: true)
        ]

        let (target, adjustment) = service.calculateGoal(for: testUserId, history: history)

        #expect(target == 7000) // unchanged
        #expect(adjustment == nil)
    }

    @Test func goalNeverIncreasesAboveMaximum() {
        // A goal already near the ceiling should clamp rather than overshoot
        let history = [
            makeGoal(daysAgo: 1, targetSteps: 19500, isAchieved: true),
            makeGoal(daysAgo: 2, targetSteps: 19500, isAchieved: true),
            makeGoal(daysAgo: 3, targetSteps: 19500, isAchieved: true)
        ]

        let (target, _) = service.calculateGoal(for: testUserId, history: history)

        #expect(target == 20000) // clamped to maximumGoal, not 21450
    }

    @Test func goalNeverDecreasesBelowMinimum() {
        let history = [
            makeGoal(daysAgo: 1, targetSteps: 3200, isAchieved: false),
            makeGoal(daysAgo: 2, targetSteps: 3200, isAchieved: false),
            makeGoal(daysAgo: 3, targetSteps: 3200, isAchieved: false)
        ]

        let (target, _) = service.calculateGoal(for: testUserId, history: history)

        #expect(target == 3000) // clamped to minimumGoal, not 2880
    }

    @Test func twoDayStreakIsNotEnoughToTriggerAdjustment() {
        // Below the 3-day threshold — should hold steady
        let history = [
            makeGoal(daysAgo: 1, targetSteps: 7000, isAchieved: true),
            makeGoal(daysAgo: 2, targetSteps: 7000, isAchieved: true)
        ]

        let (target, adjustment) = service.calculateGoal(for: testUserId, history: history)

        #expect(target == 7000)
        #expect(adjustment == nil)
    }
}
