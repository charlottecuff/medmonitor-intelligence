//
//  MainTabView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 17/07/2026.
//
//  Floating pill-style bottom navigation replacing the card-list MainMenuView.
//  Symptoms isn't in the pill — it stays reachable from inside the Risk
//  Assessment tab, where it's already surfaced contextually.

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var container: DependencyContainer
    @EnvironmentObject var session: SessionState
    @State private var selectedTab = 0

    private let tabIcons = ["chart.bar.fill", "figure.walk", "waveform.path.ecg", "pills.fill", "heart.text.square.fill", "gearshape.fill"]

    // Accessibility audit finding: the tab bar previously had no
    // VoiceOver labels at all — a screen reader user tapping through it
    // would hear nothing meaningful about which screen each icon led to.
    private let tabLabels = ["CVD Risk", "Step Goal", "Health Profile", "Medications", "Cardio Fitness", "Settings"]

    var body: some View {
        ZStack {
            MedMonitorBlurBackground()
                .ignoresSafeArea()

            Group {
                switch selectedTab {
                case 0:
                    NavigationStack {
                        RiskPredictionView(viewModel: container.makeRiskPredictionViewModel())
                            //.navigationTitle("CVD Risk")
                            .navigationBarTitleDisplayMode(.inline)
                    }
                case 1:
                    NavigationStack {
                        StepGoalView(
                            stepGoalRepository: container.stepGoalRepository,
                            goalAdjustmentRepository: container.goalAdjustmentRepository,
                            analysisService: StepGoalAnalysisService(),
                        
                            healthKitService: container.healthKitService,
                            authService: container.authService
                        )
                    }
                case 2:
                    HealthProfileView(
                        healthProfileRepository: container.healthProfileRepository,
                        authService: container.authService
                    )
                case 3:
                    MedicationView(
                        medicationRepository: container.medicationRepository,
                        notificationService: container.notificationService,
                        authService: container.authService
                    )
                case 4:
                    NavigationStack {
                        CardioFitnessView(
                            healthKitService: container.healthKitService,
                            healthProfileRepository: container.healthProfileRepository,
                            authService: container.authService
                        )
                    }
                default:
                    NavigationStack {
                        SettingsView()
                            .toolbar {
                                ToolbarItem(placement: .navigationBarTrailing) {
                                    Button(action: { session.signOut() }) {
                                        Image(systemName: "rectangle.portrait.and.arrow.right")
                                            .foregroundColor(.red)
                                    }
                                    .accessibilityLabel("Sign out")
                                }
                            }
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            pillTabBar
        }
    }

    private var pillTabBar: some View {
        HStack(spacing: 0) {
            ForEach(tabIcons.indices, id: \.self) { index in
                Button {
                    selectedTab = index
                } label: {
                    Image(systemName: tabIcons[index])
                        .medMonitorFont(size: 18, weight: selectedTab == index ? .semibold : .regular)
                        .foregroundColor(selectedTab == index ? Color(red: 0.2, green: 0.5, blue: 0.85) : Color.white.opacity(0.85))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            selectedTab == index ? Color.white.opacity(0.9) : Color.clear
                        )
                        .clipShape(Capsule())
                        .padding(.horizontal, selectedTab == index ? 2 : 0)
                }
                .accessibilityLabel(tabLabels[index])
                .accessibilityAddTraits(selectedTab == index ? [.isSelected] : [])
            }
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.94, green: 0.26, blue: 0.47),
                            Color(red: 0.94, green: 0.26, blue: 0.47)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 4)
        )
        .padding(.horizontal, 40)
        .padding(.bottom, 12)
    }
}

#Preview {
    MainTabView()
        .environmentObject(DependencyContainer.shared)
        .environmentObject(SessionState(authService: DependencyContainer.shared.authService))
}
