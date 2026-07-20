//
//  MedicationView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 17/07/2026.
//

import SwiftUI

struct MedicationView: View {
    @StateObject private var viewModel: MedicationViewModel

    init(
        medicationRepository: MedicationRepository,
        notificationService: NotificationServiceProtocol,
        authService: AuthServiceProtocol
    ) {
        _viewModel = StateObject(wrappedValue: MedicationViewModel(
            medicationRepository: medicationRepository,
            notificationService: notificationService,
            authService: authService
        ))
    }

    var body: some View {
        ZStack {
            
            MedMonitorBlurBackground()
                .ignoresSafeArea()
            VStack(spacing: 0) {
                MedMonitorTitleBar(title: "Medications")
                
                
                
                List {
                    Section("Add Medication") {
                        TextField("Name", text: $viewModel.name)
                        TextField("Dosage (e.g. 10mg)", text: $viewModel.dosage)
                        
                        DatePicker("Time", selection: $viewModel.newTime, displayedComponents: .hourAndMinute)
                        Button("Add Time") {
                            viewModel.addTime()
                        }
                        
                        if !viewModel.scheduledTimes.isEmpty {
                            ForEach(Array(viewModel.scheduledTimes.enumerated()), id: \.offset) { _, components in
                                Text(Medication.timeLabel(for: components))
                            }
                            .onDelete { offsets in
                                viewModel.removeTime(at: offsets)
                            }
                        }
                        
                        TextField("Notes (optional)", text: $viewModel.notes, axis: .vertical)
                            .lineLimit(2...4)
                        
                        Button("Save Medication") {
                            Task { await viewModel.saveMedication() }
                        }
                    }
                    
                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }
                    
                    Section("Your Medications") {
                        if viewModel.medications.isEmpty {
                            Text("No medications added yet.")
                                .foregroundColor(.secondary)
                        } else {
                            ForEach(viewModel.medications) { medication in
                                MedicationRowView(
                                    medication: medication,
                                    adherence: viewModel.adherencePercentages[medication.id] ?? 0,
                                    onTaken: { viewModel.logDose(for: medication, status: .taken) },
                                    onMissed: { viewModel.logDose(for: medication, status: .missed) }
                                )
                            }
                        }
                    }
                }
                    .scrollContentBackground(.hidden)
                    .task {
                        viewModel.loadMedications()
                    }
                    .alert("Saved", isPresented: $viewModel.isSaved) {
                        Button("OK") { }
                    } message: {
                        Text("Your medication has been added.")
                    }
            }
        }
    }
}

struct MedicationRowView: View {
    let medication: Medication
    let adherence: Double
    let onTaken: () -> Void
    let onMissed: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                VStack(alignment: .leading) {
                    Text(medication.name)
                        .font(.headline)
                    Text("\(medication.dosage) • \(medication.scheduledTimesDescription)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Text("\(Int(adherence))%")
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(adherenceColor)
            }

            HStack {
                Button("Taken", action: onTaken)
                    .buttonStyle(.borderedProminent)
                    .tint(.green)

                Button("Missed", action: onMissed)
                    .buttonStyle(.bordered)
                    .tint(.red)
            }
        }
        .padding(.vertical, 4)
    }

    private var adherenceColor: Color {
        if adherence >= 80 { return .green }
        if adherence >= 50 { return .orange }
        return .red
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
        MedicationView(
            medicationRepository: MedicationRepository(persistenceService: mockPersistence),
            notificationService: NotificationService(),
            authService: mockAuthService
        )
    }
}

