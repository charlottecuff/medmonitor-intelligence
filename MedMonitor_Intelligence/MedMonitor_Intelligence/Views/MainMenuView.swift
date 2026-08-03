//
//  MainMenuView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 23/04/2026.
//

import SwiftUI

struct MainMenuView: View {
    
    @EnvironmentObject var container: DependencyContainer
    @EnvironmentObject var session: SessionState
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "heart.circle.fill")
                            .medMonitorFont(size: 60)
                            .foregroundStyle(.red.gradient)
                        
                        Text("MedMonitor Intelligence")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Your Personal Health Companion")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        Button("Connect Health Data") { //this is a degbug button 
                            Task {
                                do {
                                    try await container.healthRepository.requestPermissions()
                                } catch {
                                    print("HealthKit permission error: \(error)")
                                }
                            }
                        }

                    }
                    .padding(.top, 40)
                    .padding(.bottom, 20)
                    
                    // Main Menu Cards
                    VStack(spacing: 16) {
                        
                        // Risk Assessment Card
                        NavigationLink(destination: RiskPredictionView(
                            viewModel: container.makeRiskPredictionViewModel()
                        )) {
                            MenuCardView(
                                icon: "heart.text.square.fill",
                                title: "CVD Risk Assessment",
                                description: "Generate and view your cardiovascular risk prediction",
                                color: .red
                            )
                        }
                        .buttonStyle(.plain)
                        
                        // Symptom Log Card
                        NavigationLink(destination: SymptomLogView(
                            symptomRepository: container.symptomRepository,
                            authService: container.authService
                        )) {
                            MenuCardView(
                                icon: "stethoscope",
                                title: "Symptoms",
                                description: "Log symptoms and view your history",
                                color: .purple
                            )
                        }
                        .buttonStyle(.plain)
                        
                        // Health Profile Card
                        NavigationLink(destination: HealthProfileView(
                            healthProfileRepository: container.healthProfileRepository,
                            authService: container.authService
                        )) {
                            MenuCardView(
                                icon: "chart.line.uptrend.xyaxis",
                                title: "Health Profile",
                                description: "Enter blood pressure, cholesterol, and other health data",
                                color: .blue
                            )
                        }
                        .buttonStyle(.plain)
                        
                        // Step Goal Card
                        NavigationLink(destination: StepGoalView(
                            stepGoalRepository: container.stepGoalRepository,
                            goalAdjustmentRepository: container.goalAdjustmentRepository,
                            analysisService: StepGoalAnalysisService(),
                            healthKitService: container.healthKitService,
                            authService: container.authService
                        )) {
                            MenuCardView(
                                icon: "figure.walk",
                                title: "Step Goal",
                                description: "Track your daily steps and adaptive goal",
                                color: .green
                            )
                        }
                        .buttonStyle(.plain)

                        
                        // Settings Card (placeholder)
                        NavigationLink(destination: Text("Settings Coming Soon")) {
                            MenuCardView(
                                icon: "gearshape.fill",
                                title: "Settings",
                                description: "Configure app preferences and profile",
                                color: .gray
                            )
                        }
                        .buttonStyle(.plain)
                        
                    }
                    .padding(.horizontal)
                    
                }
            }
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { session.signOut() }) {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .foregroundColor(.red)
                    }
                }
            }
        }
    }
}


//  - Menu Card Component



struct MenuCardView: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            Image(systemName: icon)
                .medMonitorFont(size: 40)
                .foregroundColor(.white)
                .frame(width: 70, height: 70)
                .background(color.gradient)
                .cornerRadius(16)
            
            // Text
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            // Arrow
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(16)
    }
}

#Preview {
    MainMenuView()
        .environmentObject(DependencyContainer.shared)
        .environmentObject(SessionState(authService: DependencyContainer.shared.authService))
}
