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
            
            //MedMonitorBlurBackground()
            MedMonitorGradientBackground()
                .ignoresSafeArea()
            VStack(spacing: 0) {
                MedMonitorTitleBar(title: "Medications")
                Image("LogoWordsWhite")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 280, maxHeight: 100)
                    .padding(.bottom, 0)
                    .listRowBackground(Color.clear)
                
                
                
                List {
                    MedMonitorSection(title: "Add Medication") {
                        TextField("", text: $viewModel.name, prompt: Text("Name").foregroundColor(.white.opacity(0.7)))
                        TextField("", text: $viewModel.dosage, prompt: Text("Dosage (e.g. 10mg)").foregroundColor(.white.opacity(0.7)))

                        DatePicker("Time", selection: $viewModel.newTime, displayedComponents: .hourAndMinute)
                            .tint(.white)
                        Button("Add Time") {
                            viewModel.addTime()
                        }
                        .foregroundColor(.white)

                        if !viewModel.scheduledTimes.isEmpty {
                            ForEach(Array(viewModel.scheduledTimes.enumerated()), id: \.offset) { _, components in
                                Text(Medication.timeLabel(for: components))
                                    .foregroundColor(.white.opacity(0.85))
                            }
                            .onDelete { offsets in
                                viewModel.removeTime(at: offsets)
                            }
                        }

                        TextField("", text: $viewModel.notes, prompt: Text("Notes (optional)").foregroundColor(.white.opacity(0.7)), axis: .vertical)
                            .lineLimit(2...4)
                    }

                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                    }

                    Section {
                        HStack {
                            Button("Save Medication") {
                                Task { await viewModel.saveMedication() }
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

                    MedMonitorSection(title: "Health Check-In Reminder") {
                        Toggle(isOn: Binding(
                            get: { viewModel.healthCheckReminderEnabled },
                            set: { viewModel.setHealthCheckReminderEnabled($0) }
                        )) {
                            Text("Remind me to log symptoms or blood pressure")
                                .foregroundColor(.white)
                        }
                        .tint(Color(red: 219/255, green: 31/255, blue: 108/255))

                        if viewModel.healthCheckReminderEnabled {
                            DatePicker(
                                "Reminder time",
                                selection: Binding(
                                    get: { viewModel.healthCheckReminderTime },
                                    set: { viewModel.updateHealthCheckReminderTime($0) }
                                ),
                                displayedComponents: .hourAndMinute
                            )
                            .tint(.white)
                            .foregroundColor(.white)
                        }
                    }

                    MedMonitorSection(title: "Your Medications") {
                        if viewModel.medications.isEmpty {
                            Text("No medications added yet.")
                                .foregroundColor(.white.opacity(0.7))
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

