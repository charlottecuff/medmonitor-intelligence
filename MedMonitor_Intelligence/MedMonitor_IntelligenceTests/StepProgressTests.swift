//
//  StepProgressTests.swift
//  MedMonitor_IntelligenceTests
//
//  Created by Charlotte on 11/07/2026.
//
//  Unit tests for StepGoal/StepProgress's computed properties — these are
//  plain calculations with no external dependencies, so they're tested
//  directly without needing any mocks.

import Testing
import Foundation
@testable import MedMonitor_Intelligence

struct StepProgressTests {

    // MARK: - StepGoal.progressPercentage

    @Test func progressPercentageCalculatesCorrectly() {
        let goal = StepGoal(
            userId: UUID(),
            date: Date(),
            targetSteps: 10000,
            actualSteps: 5000,
            confidence: 0.7,
            adjustmentReason: ""
        )

        #expect(goal.progressPercentage == 50.0)
    }

    @Test func progressPercentageCanExceedOneHundred() {
        let goal = StepGoal(
            userId: UUID(),
            date: Date(),
            targetSteps: 10000,
            actualSteps: 15000,
            confidence: 0.7,
            adjustmentReason: ""
        )

        #expect(goal.progressPercentage == 150.0)
    }

    @Test func progressPercentageIsZeroWhenTargetIsZero() {
        // Guards against divide-by-zero — should return 0, not crash or NaN
        let goal = StepGoal(
            userId: UUID(),
            date: Date(),
            targetSteps: 0,
            actualSteps: 500,
            confidence: 0.7,
            adjustmentReason: ""
        )

        #expect(goal.progressPercentage == 0)
    }

    // MARK: - StepGoal.stepsDifference

    @Test func stepsDifferenceIsPositiveWhenOverTarget() {
        let goal = StepGoal(
            userId: UUID(),
            date: Date(),
            targetSteps: 7000,
            actualSteps: 8500,
            confidence: 0.7,
            adjustmentReason: ""
        )

        #expect(goal.stepsDifference == 1500)
    }

    @Test func stepsDifferenceIsNegativeWhenUnderTarget() {
        let goal = StepGoal(
            userId: UUID(),
            date: Date(),
            targetSteps: 7000,
            actualSteps: 4000,
            confidence: 0.7,
            adjustmentReason: ""
        )

        #expect(goal.stepsDifference == -3000)
    }

    // MARK: - StepProgress.isGoalMet / stepsRemaining

    @Test func isGoalMetIsTrueWhenStepsMeetOrExceedGoal() {
        let progress = StepProgress(
            todaySteps: 7000,
            goalSteps: 7000,
            percentComplete: 100,
            winnignStreak: 0,
            hourlyBreakdown: [],
            lastUpdated: Date()
        )

        #expect(progress.isGoalMet == true)
        #expect(progress.stepsRemaining == 0)
    }

    @Test func stepsRemainingNeverGoesNegative() {
        // Even if somehow over-complete, "remaining" should floor at 0
        let progress = StepProgress(
            todaySteps: 9000,
            goalSteps: 7000,
            percentComplete: 128.6,
            winnignStreak: 0,
            hourlyBreakdown: [],
            lastUpdated: Date()
        )

        #expect(progress.stepsRemaining == 0)
    }

    @Test func stepsRemainingCalculatesCorrectlyWhenIncomplete() {
        let progress = StepProgress(
            todaySteps: 4000,
            goalSteps: 7000,
            percentComplete: 57.1,
            winnignStreak: 0,
            hourlyBreakdown: [],
            lastUpdated: Date()
        )

        #expect(progress.isGoalMet == false)
        #expect(progress.stepsRemaining == 3000)
    }

    // MARK: - StepProgress.peakActivityHour

    @Test func peakActivityHourFindsTheHourWithMostSteps() {
        var hourly = Array(repeating: 0, count: 24)
        hourly[9] = 1200   // busiest hour: 9am
        hourly[17] = 800

        let progress = StepProgress(
            todaySteps: 2000,
            goalSteps: 7000,
            percentComplete: 28.6,
            winnignStreak: 0,
            hourlyBreakdown: hourly,
            lastUpdated: Date()
        )

        #expect(progress.peakActivityHour == 9)
    }

    @Test func peakActivityHourIsNilWhenNoBreakdownAvailable() {
        let progress = StepProgress(
            todaySteps: 0,
            goalSteps: 7000,
            percentComplete: 0,
            winnignStreak: 0,
            hourlyBreakdown: [],
            lastUpdated: Date()
        )

        #expect(progress.peakActivityHour == nil)
    }

    // MARK: - StepProgress.averageStepsPerActiveHour

    @Test func averageStepsPerActiveHourExcludesZeroHours() {
        var hourly = Array(repeating: 0, count: 24)
        hourly[8] = 1000
        hourly[9] = 2000
        // Every other hour stays 0 and should be excluded from the average

        let progress = StepProgress(
            todaySteps: 3000,
            goalSteps: 7000,
            percentComplete: 42.9,
            winnignStreak: 0,
            hourlyBreakdown: hourly,
            lastUpdated: Date()
        )

        #expect(progress.averageStepsPerActiveHour == 1500.0) // (1000 + 2000) / 2 active hours, not / 24
    }

    @Test func averageStepsPerActiveHourIsZeroWhenNoActivity() {
        let progress = StepProgress(
            todaySteps: 0,
            goalSteps: 7000,
            percentComplete: 0,
            winnignStreak: 0,
            hourlyBreakdown: Array(repeating: 0, count: 24),
            lastUpdated: Date()
        )

        #expect(progress.averageStepsPerActiveHour == 0)
    }
}
