//
//  StepGoalViewModel.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 10/07/2026.
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class StepGoalViewModel: ObservableObject {
    
    @Published var currentGoal: StepGoal?
    @Published var progress: StepProgress?
    @Published var latestAdjustment: GoalAdjustment?
    @Published var adjustmentHistory: [GoalAdjustment] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private let stepGoalRepository: StepGoalRepository
    private let goalAdjustmentRepository: GoalAdjustmentRepository
    private let analysisService: StepGoalAnalysisService
    private let healthKitService: HealthKitServiceProtocol
    private let authService: AuthServiceProtocol
    
    init(
        stepGoalRepository: StepGoalRepository,
        goalAdjustmentRepository: GoalAdjustmentRepository,
        analysisService: StepGoalAnalysisService,
        healthKitService: HealthKitServiceProtocol,
        authService: AuthServiceProtocol
    ) {
        self.stepGoalRepository = stepGoalRepository
        self.goalAdjustmentRepository = goalAdjustmentRepository
        self.analysisService = analysisService
        self.healthKitService = healthKitService
        self.authService = authService
    }
    
    func refresh() async {
        guard let userId = authService.currentUserId() else {
            errorMessage = "You must be signed in to view your step goal."
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            // Step 1: find today's goal, or create one using the rule engine
            var goal: StepGoal
            if let existing = stepGoalRepository.fetchToday(for: userId) {
                goal = existing
                latestAdjustment = nil
            } else {
                let history = stepGoalRepository.fetchHistory(for: userId)
                let (targetSteps, adjustment) = analysisService.calculateGoal(for: userId, history: history)

                goal = StepGoal(
                    userId: userId,
                    date: Date(),
                    targetSteps: targetSteps,
                    confidence: adjustment?.confidence ?? 0.5,
                    adjustmentReason: adjustment?.reason.explanation ?? ""
                )

                if let adjustment {
                    goalAdjustmentRepository.save(adjustment)
                    latestAdjustment = adjustment
                }
            }

            // Step 2: update with real HealthKit steps
            let realSteps = try await healthKitService.fetchTodaySteps()
            goal.actualSteps = Int(realSteps)

            if goal.actualSteps >= goal.targetSteps && !goal.isAchieved {
                goal.isAchieved = true
                goal.achievedDate = Date()
            }

            stepGoalRepository.save(goal)
            currentGoal = goal

            // Step 3: build what the UI displays
            progress = StepProgress(
                todaySteps: goal.actualSteps,
                goalSteps: goal.targetSteps,
                percentComplete: goal.progressPercentage,
                winnignStreak: countAchievedStreak(for: userId),
                hourlyBreakdown: [],
                lastUpdated: Date()
            )

            adjustmentHistory = goalAdjustmentRepository.fetchHistory(for: userId)

        } catch {
            // HealthKit deliberately doesn't let apps distinguish "permission
            // denied" from "not yet determined" from other read failures, so
            // one actionable message covering all cases is more honest than
            // guessing at the exact cause from the error text.
            errorMessage = "Couldn't load your step data. Make sure Health access is enabled for MedMonitor in Settings → Health → Data Access & Devices, or tap Connect Health Data from the main menu."
        }

        isLoading = false
    }

    private func countAchievedStreak(for userId: UUID) -> Int {
        let history = stepGoalRepository.fetchHistory(for: userId)
        var streak = 0
        for goal in history {
            if goal.isAchieved {
                streak += 1
            } else {
                break
            }
        }
        return streak
    }
}

