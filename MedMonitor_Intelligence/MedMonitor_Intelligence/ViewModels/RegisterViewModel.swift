//
//  RegisterViewModel.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 20/04/2026.
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class RegisterViewModel: ObservableObject {
    // Form inputs
    @Published var firstName: String = ""
    @Published var surname: String = ""
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""

    // UI state
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var isRegistered: Bool = false

    // Inline validation errors
    @Published var emailError: String? = nil
    @Published var passwordError: String? = nil
    @Published var confirmPasswordError: String? = nil

    // Must be true before registration proceeds (UK GDPR Art. 7 consent)
    @Published var hasAcceptedConsent: Bool = false

    //added the dependency injection
    private let authService: AuthServiceProtocol

    init(authService: AuthServiceProtocol) {
        self.authService = authService
        setupValidation()  // Set up real-time validation
    }
    
    private var cancellables = Set<AnyCancellable>()

    private func setupValidation() {
        // Watch email field - validate 0.5s after user stops typing
        $email
            .debounce(for: 0.5, scheduler: RunLoop.main)
            .sink { [weak self] email in
                self?.validateEmail(email)
            }
            .store(in: &cancellables)
        
        // Watch password field
        $password
            .debounce(for: 0.5, scheduler: RunLoop.main)
            .sink { [weak self] password in
                self?.validatePassword(password)
            }
            .store(in: &cancellables)
        
        // Watch confirmPassword field
        $confirmPassword
            .debounce(for: 0.5, scheduler: RunLoop.main)
            .sink { [weak self] _ in
                self?.validatePasswordMatch()
            }
            .store(in: &cancellables)
    }
    
    private func validateEmail(_ email: String) {
        guard !email.isEmpty else {
            emailError = nil
            return
        }
        
        // Email regex pattern
        let emailRegex = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        
        if !emailPredicate.evaluate(with: email) {
            emailError = "Invalid email format"
        } else {
            emailError = nil
        }
    }

    private func validatePassword(_ password: String) {
        guard !password.isEmpty else {
            passwordError = nil
            return
        }
        
        if password.count < 8 {
            passwordError = "Password must be at least 8 characters"
        } else {
            passwordError = nil
        }
    }

    private func validatePasswordMatch() {
        guard !confirmPassword.isEmpty else {
            confirmPasswordError = nil
            return
        }
        
        if password != confirmPassword {
            confirmPasswordError = "Passwords do not match"
        } else {
            confirmPasswordError = nil
        }
    }
    
    func register() {
        errorMessage = nil
        
        // Check all fields filled
        guard !firstName.isEmpty, !surname.isEmpty, !email.isEmpty,
              !password.isEmpty, !confirmPassword.isEmpty else {
            errorMessage = "Please fill in all fields"
            return
        }
        
        // Check no validation errors
        guard emailError == nil, passwordError == nil, confirmPasswordError == nil else {
            errorMessage = "Please fix the errors before continuing"
            return
        }
        
        // Final password match check
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match"
            return
        }

        guard hasAcceptedConsent else {
            errorMessage = "You must agree to the data processing statement to continue"
            return
        }

        isLoading = true

        do {
            try authService.register(
                firstName: firstName,
                surname: surname,
                email: email,
                password: password,
                consentGivenAt: Date()
            )
            
            isRegistered = true
            password = ""  // Security
            confirmPassword = ""
            
        } catch {
            errorMessage = error.localizedDescription
            isRegistered = false
        }
        
        isLoading = false
    }
}
