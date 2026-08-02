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
    @Published var stepGoalHistory: [StepGoal] = []
    @Published var achievements: [Achievement] = []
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
        // Prevent overlapping calls: .task, .refreshable, and scenePhase
        // becoming .active can all fire close together, and since this
        // function awaits mid-way through, a second call could see "no
        // goal for today yet" before the first call's save() commits —
        // creating duplicate GoalAdjustment rows for the same day.
        guard !isLoading else { return }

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

            // Step 2: update with real HealthKit steps. Make sure read
            // access has actually been granted first — without this,
            // fetchTodaySteps() comes back as HKError.errorNoData
            // regardless of whether the user has step data, since HealthKit
            // deliberately can't tell us "denied" from "no data".
            try? await healthKitService.requestPermissions()
            let realSteps = (try? await healthKitService.fetchTodaySteps()) ?? 0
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
                winningStreak: countAchievedStreak(for: userId),
                hourlyBreakdown: [],
                lastUpdated: Date()
            )

            adjustmentHistory = goalAdjustmentRepository.fetchHistory(for: userId)
            stepGoalHistory = stepGoalRepository.fetchHistory(for: userId, days: 14)
            achievements = computeAchievements(history: stepGoalHistory, streak: progress?.winningStreak ?? 0)

        } catch {
            // HealthKit deliberately doesn't let apps distinguish "permission
            // denied" from "not yet determined" from other read failures, so
            // one actionable message covering all cases is more honest than
            // guessing at the exact cause from the error text.
            errorMessage = "Couldn't load your step data. Make sure Health access is enabled for MedMonitor in Settings → Health → Data Access & Devices, or tap Connect Health Data from the main menu."
        }

        isLoading = false
    }

    // Recomputed fresh on every refresh rather than persisted — with only
    // four fixed, deterministic conditions, recalculating from history is
    // simpler than keeping a separately-stored "earned" record in sync.
    private func computeAchievements(history: [StepGoal], streak: Int) -> [Achievement] {
        let hasMetAnyGoal = history.contains { $0.isAchieved } || (currentGoal?.isAchieved ?? false)

        let conditions: [(title: String, isEarned: Bool)] = [
            ("First Goal Met", hasMetAnyGoal),
            ("3 Day Streak", streak >= 3),
            ("7 Day Streak", streak >= 7),
            ("30 Day Streak", streak >= 30)
        ]

        return conditions.map { title, isEarned in
            Achievement(title: title, earnedDate: isEarned ? Date() : nil, isEarned: isEarned)
        }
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

