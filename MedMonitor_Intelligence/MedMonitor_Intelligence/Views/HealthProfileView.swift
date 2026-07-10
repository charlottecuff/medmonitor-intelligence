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
        Form {
            Section("About You") {
                TextField("Age", text: $viewModel.age)
                    .keyboardType(.numberPad)

                Picker("Gender", selection: $viewModel.gender) {
                    Text("Female").tag(0.0)
                    Text("Male").tag(1.0)
                }
            }

            Section("Body Measurements") {
                TextField("Height (cm)", text: $viewModel.height)
                    .keyboardType(.decimalPad)
                TextField("Weight (kg)", text: $viewModel.weight)
                    .keyboardType(.decimalPad)
            }

            Section("Blood Pressure") {
                TextField("Systolic (mmHg)", text: $viewModel.systolicBP)
                    .keyboardType(.numberPad)
                TextField("Diastolic (mmHg)", text: $viewModel.diastolicBP)
                    .keyboardType(.numberPad)
                Text("Used if your device doesn't record blood pressure automatically.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Section("Blood Test Results") {
                Picker("Cholesterol", selection: $viewModel.cholesterol) {
                    Text("Normal").tag(1.0)
                    Text("Above Normal").tag(2.0)
                    Text("High").tag(3.0)
                }
                Picker("Glucose", selection: $viewModel.glucose) {
                    Text("Normal").tag(1.0)
                    Text("Above Normal").tag(2.0)
                    Text("High").tag(3.0)
                }
            }

            Section("Lifestyle") {
                Toggle("Smoker", isOn: $viewModel.smokes)
                Toggle("Drinks Alcohol", isOn: $viewModel.alcohol)
            }

            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
            }

            Section {
                Button("Save") {
                    viewModel.save()
                }
            }
        }
        .navigationTitle("Health Profile")
        .alert("Saved", isPresented: $viewModel.isSaved) {
            Button("OK") { }
        } message: {
            Text("Your health profile has been updated.")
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
