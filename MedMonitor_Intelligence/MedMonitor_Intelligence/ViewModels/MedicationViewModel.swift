//
//  MedicationViewModel.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 15/07/2026.
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class MedicationViewModel: ObservableObject {

    // Add-medication form state
    @Published var name: String = ""
    @Published var dosage: String = ""
    @Published var notes: String = ""
    @Published var newTime: Date = Date()
    @Published var scheduledTimes: [DateComponents] = []

    // List/display state
    @Published var medications: [Medication] = []
    @Published var adherencePercentages: [UUID: Double] = [:]
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var isSaved: Bool = false

    private let medicationRepository: MedicationRepository
    private let notificationService: NotificationServiceProtocol
    private let authService: AuthServiceProtocol

    init(
        medicationRepository: MedicationRepository,
        notificationService: NotificationServiceProtocol,
        authService: AuthServiceProtocol
    ) {
        self.medicationRepository = medicationRepository
        self.notificationService = notificationService
        self.authService = authService
    }

    // - Building the time list in the form
    func addTime() {
        let components = Calendar.current.dateComponents([.hour, .minute], from: newTime)
        scheduledTimes.append(components)
    }

    func removeTime(at offsets: IndexSet) {
        scheduledTimes.remove(atOffsets: offsets)
    }

    // - Load medications + their adherence
    func loadMedications() {
        guard let userId = authService.currentUserId() else {
            errorMessage = "You must be signed in to view your medications."
            return
        }

        isLoading = true
        medications = medicationRepository.fetchActive(for: userId)

        var percentages: [UUID: Double] = [:]
        for medication in medications {
            percentages[medication.id] = medicationRepository.adherencePercentage(for: medication)
        }
        adherencePercentages = percentages

        isLoading = false
    }

    // - Save a new medication and schedule its reminders
    func saveMedication() async {
        errorMessage = nil

        guard let userId = authService.currentUserId() else {
            errorMessage = "You must be signed in to add a medication."
            return
        }

        guard !name.isEmpty, !scheduledTimes.isEmpty else {
            errorMessage = "Please enter a name and at least one scheduled time."
            return
        }

        let medication = Medication(
            userId: userId,
            name: name,
            dosage: dosage,
            scheduledTimes: scheduledTimes,
            notes: notes
        )

        medicationRepository.save(medication)

        do {
            let granted = try await notificationService.requestPermission()
            if granted {
                await notificationService.scheduleReminders(for: medication)
            } else {
                errorMessage = "Medication saved, but notifications are disabled — enable them in Settings to get reminders."
            }
        } catch {
            errorMessage = "Medication saved, but reminders couldn't be scheduled: \(error.localizedDescription)"
        }


        // Reset the form
        name = ""
        dosage = ""
        notes = ""
        scheduledTimes = []
        isSaved = true

        loadMedications()
    }

    // - Mark a dose taken or missed
    func logDose(for medication: Medication, status: DoseStatus) {
        guard let userId = authService.currentUserId() else { return }

        let log = MedicationLog(
            medicationId: medication.id,
            userId: userId,
            scheduledTime: Date(),
            status: status
        )

        medicationRepository.logDose(log)
        loadMedications() // refresh adherence percentages
    }

    // - Deactivate (soft-delete) a medication
    func deactivate(_ medication: Medication) {
        var updated = medication
        updated.isActive = false
        medicationRepository.save(updated)
        notificationService.cancelReminders(for: medication.id)
        loadMedications()
    }
}

