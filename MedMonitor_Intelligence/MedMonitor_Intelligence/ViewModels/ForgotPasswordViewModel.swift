//
//  ForgotPasswordViewModel.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 02/08/2026.
//
//  There is no backend/email service to verify identity through, so
//  biometric confirmation stands in for the old password the user has
//  forgotten. A successful Face ID/Touch ID scan proves this is the
//  device owner, which is what a password normally proves.

import Foundation
import SwiftUI
import Combine

@MainActor
final class ForgotPasswordViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var newPassword: String = ""
    @Published var confirmPassword: String = ""
    @Published var isVerified: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var isResetComplete: Bool = false

    private let authService: AuthServiceProtocol
    private let biometricService: BiometricServiceProtocol

    init(authService: AuthServiceProtocol, biometricService: BiometricServiceProtocol) {
        self.authService = authService
        self.biometricService = biometricService
    }

    var biometricTypeName: String {
        biometricService.biometricType
    }

    var biometricIsAvailable: Bool {
        biometricService.isAvailable
    }

    // Step 1: confirm device ownership via biometrics before allowing a
    // new password to be set at all.
    func verifyIdentity() async {
        errorMessage = nil

        guard !email.isEmpty else {
            errorMessage = "Please enter your account email."
            return
        }

        guard biometricService.isAvailable else {
            errorMessage = "Face ID/Touch ID isn't set up on this device, so password reset isn't available without it."
            return
        }

        isLoading = true
        do {
            let reason = "Verify it's you to reset your MedMonitor password"
            _ = try await biometricService.authenticate(reason: reason)
            isVerified = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    // Step 2: set the new password, only reachable after verifyIdentity()
    // has already succeeded.
    func resetPassword() {
        errorMessage = nil

        guard isVerified else {
            errorMessage = "Please verify your identity first."
            return
        }

        guard !newPassword.isEmpty, newPassword == confirmPassword else {
            errorMessage = "Passwords must match."
            return
        }

        do {
            try authService.resetPassword(email: email, newPassword: newPassword)
            isResetComplete = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
