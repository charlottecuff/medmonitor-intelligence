//
//  StepGoalView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 10/07/2026.
//

import SwiftUI

struct StepGoalView: View {
    @StateObject private var viewModel: StepGoalViewModel
    @Environment(\.scenePhase) private var scenePhase

    init(
        stepGoalRepository: StepGoalRepository,
        goalAdjustmentRepository: GoalAdjustmentRepository,
        analysisService: StepGoalAnalysisService,
        healthKitService: HealthKitServiceProtocol,
        authService: AuthServiceProtocol
    ) {
        _viewModel = StateObject(wrappedValue: StepGoalViewModel(
            stepGoalRepository: stepGoalRepository,
            goalAdjustmentRepository: goalAdjustmentRepository,
            analysisService: analysisService,
            healthKitService: healthKitService,
            authService: authService
        ))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                if viewModel.isLoading && viewModel.progress == nil {
                    ProgressView("Loading your step goal...")
                        .padding(.top, 80)
                } else if let error = viewModel.errorMessage, viewModel.progress == nil {
                    ErrorStateView(message: error)
                } else if let progress = viewModel.progress {
                    StepProgressCardView(progress: progress)

                    if let adjustment = viewModel.latestAdjustment {
                        AdjustmentBannerView(adjustment: adjustment)
                    }

                    if !viewModel.adjustmentHistory.isEmpty {
                        AdjustmentHistoryView(history: viewModel.adjustmentHistory)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Step Goal")
        .task {
            await viewModel.refresh()
        }
        .refreshable {
            await viewModel.refresh()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                Task { await viewModel.refresh() }
            }
        }
    }
}
// the progress ring:
//By default that arc starts at the 3 o'clock position and goes clockwise
// this logic was adapted using this tutorial YouTube  https://www.youtube.com/watch?v=ikoS43QtLYE&themeRefresh=1 
struct StepProgressCardView: View {
    let progress: StepProgress

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 16)
                Circle()
                    .trim(from: 0, to: min(progress.percentComplete / 100, 1.0))
                    .stroke(progress.isGoalMet ? Color.green : Color.blue, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack {
                    Text("\(progress.todaySteps)")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                    Text("of \(progress.goalSteps) steps")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .frame(width: 180, height: 180)
            .padding(.top, 16)

            if progress.isGoalMet {
                Label("Goal achieved today!", systemImage: "checkmark.circle.fill")
                    .foregroundColor(.green)
                    .font(.headline)
            } else {
                Text("\(progress.stepsRemaining) steps to go")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            if progress.winnignStreak > 0 {
                HStack {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                    Text("\(progress.winnignStreak) day streak")
                        .fontWeight(.semibold)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(20)
    }
}

struct AdjustmentBannerView: View {
    let adjustment: GoalAdjustment

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Goal Updated", systemImage: "arrow.up.arrow.down.circle.fill")
                .font(.headline)
                .foregroundColor(.blue)
            Text(adjustment.summary)
                .font(.subheadline)
            Text(adjustment.reason.explanation)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.blue.opacity(0.08))
        .cornerRadius(12)
    }
}

struct AdjustmentHistoryView: View {
    let history: [GoalAdjustment]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Adjustment History")
                .font(.title3)
                .fontWeight(.bold)

            ForEach(history) { adjustment in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("\(adjustment.previousGoal) → \(adjustment.newGoal) steps")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                        Spacer()
                        Text(adjustment.date.formatted(date: .abbreviated, time: .omitted))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Text(adjustment.reason.explanation)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.gray.opacity(0.05))
                .cornerRadius(12)
            }
        }
    }
}

struct ErrorStateView: View {
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            Text(message)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
        }
        .padding(40)
    }
}


#Preview {
    let mockPersistence = PersistenceService(inMemory: true)
    let mockKeychain = KeychainManager()
    let mockBiometric = BiometricAuthService()
    let mockUserRepo = UserRepository(persistenceService: mockPersistence)
    let mockAuthService = AuthenticationService(
        keychainService: mockKeychain,
        biometricService: mockBiometric,
        userRepository: mockUserRepo
    )

    NavigationStack {
        StepGoalView(
            stepGoalRepository: StepGoalRepository(persistenceService: mockPersistence),
            goalAdjustmentRepository: GoalAdjustmentRepository(persistenceService: mockPersistence),
            analysisService: StepGoalAnalysisService(),
            healthKitService: HealthKitService(),
            authService: mockAuthService
        )
    }
}

