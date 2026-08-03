//
//  HealthProfileView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 08/07/2026.
//
//  Manual entry for health data HealthKit cannot supply (cholesterol,
//  glucose, smoking, alcohol) or rarely has (blood pressure, height/weight).

import SwiftUI

struct HealthProfileView: View {
    @StateObject private var viewModel: HealthProfileViewModel

    init(healthProfileRepository: HealthProfileRepository, authService: AuthServiceProtocol) {
        _viewModel = StateObject(wrappedValue: HealthProfileViewModel(
            healthProfileRepository: healthProfileRepository,
            authService: authService
        ))
    }

    var body: some View {
        ZStack {
            
            //MedMonitorBlurBackground()
            MedMonitorGradientBackground()
                .ignoresSafeArea()
            VStack(spacing: 0) {
                MedMonitorTitleBar(title: "Health Profile")
                Image("LogoWordsWhite")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 280, maxHeight: 100)
                    .padding(.bottom, 0)
                    .listRowBackground(Color.clear)
               
                Form {
                   
                    
                    MedMonitorSection(title: "About You") {
                        TextField("", text: $viewModel.age, prompt: Text("Age").foregroundColor(.white.opacity(0.7)))
                            .keyboardType(.numberPad)

                        Picker("Gender", selection: $viewModel.gender) {
                            Text("Female").foregroundColor(.white.opacity(0.7)).tag(0.0)
                            Text("Male").foregroundColor(.white.opacity(0.7)).tag(1.0)
                        }
                        .tint(.white)
                    }

                    MedMonitorSection(title: "Body Measurements") {
                        TextField("", text: $viewModel.height, prompt: Text("Height (cm)").foregroundColor(.white.opacity(0.7)))
                            .keyboardType(.decimalPad)
                        TextField("", text: $viewModel.weight, prompt: Text("Weight (kg)").foregroundColor(.white.opacity(0.7)))
                            .keyboardType(.decimalPad)
                    }

                    MedMonitorSection(title: "Blood Pressure") {
                        TextField("", text: $viewModel.systolicBP, prompt: Text("Systolic (mmHg)").foregroundColor(.white.opacity(0.7)))
                            .keyboardType(.numberPad)
                        TextField("", text: $viewModel.diastolicBP, prompt: Text("Diastolic (mmHg)").foregroundColor(.white.opacity(0.7)))
                            .keyboardType(.numberPad)
                        Text("Used if your device doesn't record blood pressure automatically.")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }

                    MedMonitorSection(title: "Blood Test Results") {
                        Picker("Cholesterol", selection: $viewModel.cholesterol) {
                            Text("Normal").foregroundColor(.white.opacity(0.7)).tag(1.0)
                            Text("Above Normal").foregroundColor(.white.opacity(0.7)).tag(2.0)
                            Text("High").foregroundColor(.white.opacity(0.7)).tag(3.0)
                        }
                        .tint(.white)
                        Picker("Glucose", selection: $viewModel.glucose) {
                            Text("Normal").foregroundColor(.white.opacity(0.7)).tag(1.0)
                            Text("Above Normal").foregroundColor(.white.opacity(0.7)).tag(2.0)
                            Text("High").foregroundColor(.white.opacity(0.7)).tag(3.0)
                        }
                        .tint(.white)
                    }

                    MedMonitorSection(title: "Lifestyle") {
                        Toggle("Smoker", isOn: $viewModel.smokes)
                        Toggle("Drinks Alcohol", isOn: $viewModel.alcohol)
                    }

                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                    
                    Section {
                        HStack {
                            Button("Save") {
                                viewModel.save()
                            }
                            .medMonitorFont(size: 18, weight: .semibold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .frame(height: 44)
                            .background(
                                Color(red: 219/255, green: 31/255, blue: 108/255)
                            )
                            .cornerRadius(30)

                            Spacer()
                        }
                    }
                    .listRowBackground(Color.clear)

                   
                }
                
                .scrollContentBackground(.hidden)
            }
            
            .alert("Saved", isPresented: $viewModel.isSaved) {
                Button("OK") { }
            } message: {
                Text("Your health profile has been updated.")
            }
            
        }
       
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
        HealthProfileView(
            healthProfileRepository: HealthProfileRepository(persistenceService: mockPersistence),
            authService: mockAuthService
        )
    }
}
