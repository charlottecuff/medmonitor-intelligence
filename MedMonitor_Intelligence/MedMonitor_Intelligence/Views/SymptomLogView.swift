//
//  SymptomLogView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 14/07/2026.
//

import SwiftUI

struct SymptomLogView: View {
    @StateObject private var viewModel: SymptomViewModel

    init(symptomRepository: SymptomRepository, authService: AuthServiceProtocol) {
        _viewModel = StateObject(wrappedValue: SymptomViewModel(
            symptomRepository: symptomRepository,
            authService: authService
        ))
    }

    var body: some View {
        ZStack {
            MedMonitorBlurBackground()
                .ignoresSafeArea()

            VStack(spacing: 0) {
                MedMonitorTitleBar(title: "Symptoms")

                List {
                    Section("Log a Symptom") {
                        Picker("Type", selection: $viewModel.selectedType) {
                            ForEach(SymptomType.allCases, id: \.self) { type in
                                Text(type.displayName).tag(type)
                            }
                        }

                        Stepper(
                            "Severity: \(viewModel.severity) (\(Symptom.severityLabel(for: viewModel.severity)))",
                            value: $viewModel.severity,
                            in: 1...5
                        )

                        TextField("Notes (optional)", text: $viewModel.note, axis: .vertical)
                            .lineLimit(3...6)

                        Button("Log Symptom") {
                            viewModel.logSymptom()
                        }
                    }

                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }

                    Section("History") {
                        if viewModel.symptomHistory.isEmpty {
                            Text("No symptoms logged yet.")
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(viewModel.symptomHistory) { symptom in
                                SymptomRowView(symptom: symptom)
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
                .task {
                    viewModel.loadHistory()
                }
                .alert("Logged", isPresented: $viewModel.isSaved) {
                    Button("OK") { }
                } message: {
                    Text("Your symptom has been recorded.")
                }
            }
        }
    }
}
struct SymptomRowView: View {
    let symptom: Symptom

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(symptom.type.displayName)
                    .font(.headline)
                Spacer()
                Text(symptom.severityDescription)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(severityColor.opacity(0.15))
                    .foregroundColor(severityColor)
                    .cornerRadius(8)
            }

            if !symptom.note.isEmpty {
                Text(symptom.note)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Text(symptom.timestamp.formatted(date: .abbreviated, time: .shortened))
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }

    private var severityColor: Color {
        symptom.isSevere ? .red : (symptom.severity >= 2 ? .orange : .green)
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
        SymptomLogView(
            symptomRepository: SymptomRepository(persistenceService: mockPersistence),
            authService: mockAuthService
        )
    }
}

