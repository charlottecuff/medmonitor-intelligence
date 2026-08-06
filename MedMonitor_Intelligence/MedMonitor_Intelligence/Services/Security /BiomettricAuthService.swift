//
//  BiometricAuthService.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 20/04/2026.
//
//  Wraps Apple's LocalAuthentication framework for Face ID and Touch ID.
//  The app never sees biometric data. Instead it asks the OS to verify identity
//  and receives only a success/failure response. This is privacy-by-design,
//  which is important for a healthcare application.
//  Conforms to BiometricServiceProtocol so a mock can replace it in tests.

import Foundation
import LocalAuthentication

// - Biometric Errors
// Typed errors make it easy for the ViewModel to show the right message to the user.
enum BiometricError: LocalizedError {
    case notAvailable
    case notEnrolled
    case authenticationFailed
    case userCancelled
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .notAvailable:        return "Biometric authentication is not available on this device."
        case .notEnrolled:         return "No biometrics are enrolled. Please set up Face ID or Touch ID in Settings."
        case .authenticationFailed: return "Authentication failed. Please try again."
        case .userCancelled:       return "Authentication was cancelled."
        case .unknown(let error):  return error.localizedDescription
        }
    }
}

// - BiometricAuthService
final class BiometricAuthService: BiometricServiceProtocol {

    // A fresh LAContext is created per authentication attempt.
    // Reusing the same context after failure can cause unexpected behaviour.
    private func makeContext() -> LAContext {
        return LAContext()
    }

    //  isAvailable
    // Returns true if the device has Face ID or Touch ID configured.
    // Must be called before authenticate() — if false, show password fallback.
    var isAvailable: Bool {
        var error: NSError?
        return makeContext().canEvaluatePolicy(
            .deviceOwnerAuthenticationWithBiometrics,
            error: &error
        )
    }

    //  biometricType
    // Returns a human-readable string for the UI ("Face ID", "Touch ID", or "None").
    // canEvaluatePolicy must be called first to populate biometryType.
    var biometricType: String {
        let context = makeContext()
        var error: NSError?
        context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)

        switch context.biometryType {
        case .faceID:   return "Face ID"
        case .touchID:  return "Touch ID"
        case .opticID:  return "Optic ID"
        default:        return "None"
        }
    }

    //  authenticate
    // Presents the system biometric prompt to the user.
    // Uses withCheckedThrowingContinuation to bridge LAContext's callback
    // API into Swift's modern async/await model.
    // Throws a typed BiometricError so the ViewModel can handle each case.
    func authenticate(reason: String) async throws -> Bool {
        let context = makeContext()

        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil) else {
            throw BiometricError.notAvailable
        }

        return try await withCheckedThrowingContinuation { continuation in
            context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: reason
            ) { success, error in
                if success {
                    continuation.resume(returning: true)
                    return
                }

                guard let laError = error as? LAError else {
                    continuation.resume(throwing: BiometricError.unknown(error!))
                    return
                }

                switch laError.code {
                case .userCancel, .appCancel, .systemCancel:
                    continuation.resume(throwing: BiometricError.userCancelled)
                case .biometryNotEnrolled:
                    continuation.resume(throwing: BiometricError.notEnrolled)
                case .authenticationFailed:
                    continuation.resume(throwing: BiometricError.authenticationFailed)
                default:
                    continuation.resume(throwing: BiometricError.unknown(laError))
                }
            }
        }
    }
}
