//
//  HealthProfileViewModel.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 08/07/2026.
//
//
//  Loads any existing profile for the signed-in current user, and
//  saves edits back to Core Data via HealthProfileRepository.

import Foundation
import SwiftUI
import Combine

@MainActor
final class HealthProfileViewModel: ObservableObject {

    @Published var age: String = ""
    @Published var gender: Double = 1        // 0 = female, 1 = male
    @Published var height: String = ""       // cm
    @Published var weight: String = ""       // kg
    @Published var cholesterol: Double = 1   // 1 = normal, 2 = above normal, 3 = high
    @Published var glucose: Double = 1       // 1 = normal, 2 = above normal, 3 = high
    @Published var smokes: Bool = false
    @Published var alcohol: Bool = false
    @Published var systolicBP: String = ""
    @Published var diastolicBP: String = ""

    @Published var isSaved: Bool = false
    @Published var errorMessage: String?

    private let healthProfileRepository: HealthProfileRepository
    private let authService: AuthServiceProtocol

    init(healthProfileRepository: HealthProfileRepository, authService: AuthServiceProtocol) {
        self.healthProfileRepository = healthProfileRepository
        self.authService = authService
        loadExistingProfile()
    }

    private func loadExistingProfile() {
        guard let userId = authService.currentUserId(),
              let profile = healthProfileRepository.fetch(for: userId) else {
            return
        }

        age = String(Int(profile.age))
        gender = profile.gender
        height = profile.height > 0 ? String(Int(profile.height)) : "" + "(cm)"
        weight = profile.weight > 0 ? String(Int(profile.weight)) : "" + "(kg)"
        cholesterol = profile.cholesterol
        glucose = profile.glucose
        smokes = profile.smokes == 1
        alcohol = profile.alcohol == 1
        systolicBP = profile.manualSystolicBP > 0 ? String(Int(profile.manualSystolicBP)) : "" + "(mmHg)"
        diastolicBP = profile.manualDiastolicBP > 0 ? String(Int(profile.manualDiastolicBP)) : "" + "(mmHg)"
    }

    func save() {
        errorMessage = nil

        guard let userId = authService.currentUserId() else {
            errorMessage = "You must be signed in to save health data."
            return
        }

        let profile = HealthProfile(
            userId: userId,
            age: Double(age) ?? 45,
            gender: gender,
            height: Double(height) ?? 0,
            weight: Double(weight) ?? 0,
            cholesterol: cholesterol,
            glucose: glucose,
            smokes: smokes ? 1 : 0,
            alcohol: alcohol ? 1 : 0,
            manualSystolicBP: Double(systolicBP) ?? 0,
            manualDiastolicBP: Double(diastolicBP) ?? 0
        )

        healthProfileRepository.save(profile)
        isSaved = true
    }
}
