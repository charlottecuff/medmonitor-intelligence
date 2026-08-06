//
//  CardioFitnessView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 29/07/2026.
//

import SwiftUI

struct CardioFitnessView: View {
    @StateObject private var viewModel: CardioFitnessViewModel

    init(
        healthKitService: HealthKitServiceProtocol,
        healthProfileRepository: HealthProfileRepository,
        authService: AuthServiceProtocol
    ) {
        _viewModel = StateObject(wrappedValue: CardioFitnessViewModel(
            healthKitService: healthKitService,
            healthProfileRepository: healthProfileRepository,
            authService: authService
        ))
    }

    var body: some View {
        ZStack {
            MedMonitorGradientBackground()
                .ignoresSafeArea()

            VStack(spacing: 0) {
                MedMonitorTitleBar(title: "Cardio Fitness")

                ScrollView {
                    VStack(spacing: 24) {
                        if viewModel.isLoading {
                            ProgressView("Loading your Cardio Fitness data...")
                                .padding(.top, 80)
                        } else if let reading = viewModel.latestReading {
                            CardioFitnessCardView(
                                reading: reading,
                                level: viewModel.fitnessLevel
                            )

                            if viewModel.monthlyAverages.count > 1 {
                                CardioFitnessTrendChartView(
                                    monthlyAverages: viewModel.monthlyAverages,
                                    averageLevel: viewModel.averageLevel,
                                    levelDurationInMonths: viewModel.currentLevelDurationInMonths,
                                    dateRangeDescription: viewModel.historyDateRangeDescription
                                )
                            }
                        } else if let error = viewModel.errorMessage {
                            ErrorStateView(message: error)
                        }
                    }
                    .padding()
                }
            }
        }
        .task {
            await viewModel.loadCardioFitness()
        }
        .refreshable {
            await viewModel.loadCardioFitness()
        }
    }
}

struct CardioFitnessCardView: View {
    let reading: CardioFitnessReading
    let level: CardioFitnessLevel?

    var body: some View {
        VStack(spacing: 12) {
            Label("Cardio Fitness", systemImage: "heart.fill")
                .font(.headline)
                .foregroundColor(.white)

            Text(String(format: "%.1f", reading.vo2Max))
                .medMonitorFont(size: 48, weight: .bold, design: .rounded)
                .foregroundColor(.white)

            Text("mL/kg/min · VO2 Max")
                .font(.caption)
                .foregroundColor(.white.opacity(0.8))

            if let level {
                Text(level.rawValue)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(Color(red: 219/255, green: 31/255, blue: 108/255))
                    .cornerRadius(20)
            }

            Text("Last updated \(reading.date.formatted(date: .abbreviated, time: .omitted))")
                .font(.caption2)
                .foregroundColor(.white.opacity(0.6))
        }
        .padding()
        .frame(maxWidth: .infinity)
        .medMonitorCardBackground()
        .cornerRadius(20)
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

    CardioFitnessView(
        healthKitService: HealthKitService(),
        healthProfileRepository: HealthProfileRepository(persistenceService: mockPersistence),
        authService: mockAuthService
    )
}
