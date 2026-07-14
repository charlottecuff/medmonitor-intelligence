//
//  SymptomViewModel.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 14/07/2026.
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class SymptomViewModel: ObservableObject {

    // Form state — bound directly to the log form's controls
    @Published var selectedType: SymptomType = .chestPain
    @Published var severity: Int = 1
    @Published var note: String = ""

    // History/display state
    @Published var symptomHistory: [Symptom] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var isSaved: Bool = false

    private let symptomRepository: SymptomRepository
    private let authService: AuthServiceProtocol

    init(symptomRepository: SymptomRepository, authService: AuthServiceProtocol) {
        self.symptomRepository = symptomRepository
        self.authService = authService
    }
    func loadHistory() {
        guard let userId = authService.currentUserId() else {
            errorMessage = "You must be signed in to view your symptom history."
            return
        }

        isLoading = true
        symptomHistory = symptomRepository.fetchHistory(for: userId)
        isLoading = false
    }
    func logSymptom() {
        errorMessage = nil

        guard let userId = authService.currentUserId() else {
            errorMessage = "You must be signed in to log a symptom."
            return
        }

        // Defensive clamp — the UI control (Stepper/Picker) should already
        // constrain this to 1-5, but the model has no guarantee of that on
        // its own, so re-checking here costs nothing and prevents bad data
        // reaching the database if the UI ever changes.
        let clampedSeverity = min(max(severity, 1), 5)

        let symptom = Symptom(
            userId: userId,
            type: selectedType,
            severity: clampedSeverity,
            note: note
        )

        symptomRepository.save(symptom)

        // Reset the form so it's ready for the next entry
        note = ""
        severity = 1
        isSaved = true

        loadHistory()
    }
}

