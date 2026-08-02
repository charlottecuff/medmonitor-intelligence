//
//  AuthViewModel.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 20/04/2026.
//

import Foundation
import SwiftUI
import Combine

@MainActor  //  @MainActor makes sure all UI updates happen on main thread
final class AuthViewModel: ObservableObject {
    // Form inputs (bound to TextFields)
    @Published var email: String = ""
    @Published var password: String = ""

    // UI state (automatically updates view when changed)
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var isSignedIn: Bool = false
    @Published var showBiometricOption: Bool = false
    
    private let authService: AuthServiceProtocol
    private let biometricService: BiometricServiceProtocol

    init(authService: AuthServiceProtocol, biometricService: BiometricServiceProtocol) {
        self.authService = authService
        self.biometricService = biometricService
        
        // Check device capability
        self.showBiometricOption = biometricService.isAvailable
        
        // Auto-check if session is still valid
        checkSession()
    }
    
    func checkSession() {
        isSignedIn = authService.isSessionValid()
    }

    // Face ID/Touch ID still needs to know which account to unlock, so
    // pre-filling the last signed-in email saves a returning user from
    // having to type it in again before they can use biometrics at all.
    func prefillLastSignedInEmail() {
        if let lastEmail = authService.lastSignedInEmail() {
            email = lastEmail
        }
    }

    var biometricTypeName: String {
        biometricService.biometricType
    }

    var biometricIconName: String {
        switch biometricService.biometricType {
        case "Face ID": return "faceid"
        case "Touch ID": return "touchid"
        case "Optic ID": return "opticid"
        default: return "lock.shield"
        }
    }
    
    func signIn() {
        errorMessage = nil  // Clear previous errors
        
        // Validate
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter both email and password"
            return
        }
        
        isLoading = true  // Show spinner
        
        do {
            try authService.signIn(email: email, password: password)
            isSignedIn = true  // View automatically navigates
            password = ""  // Security: clear password
        } catch {
            errorMessage = error.localizedDescription  //  View shows alert
            isSignedIn = false
        }
        
        isLoading = false  // Hide spinner
    }
    
    func biometricSignIn() async {
        errorMessage = nil
        
        guard !email.isEmpty else {
            errorMessage = "Please enter your email address"
            return
        }
        
        isLoading = true
        
        do {
            try await authService.biometricSignIn(email: email)
            isSignedIn = true
        } catch {
            errorMessage = error.localizedDescription
            isSignedIn = false
        }
        
        isLoading = false
    }
    
    func signOut() {
        authService.signOut()
        isSignedIn = false
        email = ""
        password = ""
        errorMessage = nil
    }
}
