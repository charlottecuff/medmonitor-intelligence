//
//  AuthenticationService.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 20/04/2026.
//
//  Handles user registration, sign-in, biometric authentication, and session management.
//  Passwords are hashed using CryptoKit HMAC-SHA256 with unique salts per user.
//
//  Session timeout is 5 minutes for UK GDPR compliance.
//  Session management:
//      rather than staying signed in forever, the app recoreds a timestamp evertime the
//      "touched", and the isSessionVaild() checks wehter more than 5 minutes have passed.
//
//  KeychainKey() - builds a uniquie, namespaced string key so the user's salt and hash are stored


import Foundation
import CryptoKit

//  - Authentication Errors

enum AuthError: LocalizedError {
    case userAlreadyExists
    case invalidCredentials
    case weakPassword
    case keychainError(String)
    case biometricNotAvailable
    case sessionExpired
    
    var errorDescription: String? {
        switch self {
        case .userAlreadyExists:
            return "An account with this email already exists."
        case .invalidCredentials:
            return "Invalid email or password."
        case .weakPassword:
            return "Password must be at least 8 characters with uppercase, lowercase, and numbers."
        case .keychainError(let message):
            return "Keychain error: \(message)"
        case .biometricNotAvailable:
            return "Biometric authentication is not available on this device."
        case .sessionExpired:
            return "Your session has expired. Please sign in again."
        }
    }
}

// - Session Constants

private enum SessionKey {
    static let lastActiveDate = "com.medmonitor.lastActiveDate"
    static let currentUserID = "com.medmonitor.currentUserID"
    static let lastSignedInEmail = "com.medmonitor.lastSignedInEmail"
}


private enum SessionTimeout {
    static let seconds: TimeInterval = 300 // 5 minutes
}

// - Authentication Service

final class AuthenticationService: AuthServiceProtocol {
    
    private let keychainService: KeychainServiceProtocol
    private let biometricService: BiometricServiceProtocol
    private let userRepository: UserRepository
    private let userDefaults: UserDefaults
    
    //  - Initialization
    
    init(
        keychainService: KeychainServiceProtocol,
        biometricService: BiometricServiceProtocol,
        userRepository: UserRepository,
        userDefaults: UserDefaults = .standard
    ) {
        self.keychainService = keychainService
        self.biometricService = biometricService
        self.userRepository = userRepository
        self.userDefaults = userDefaults
    }
    
    // - Registration
    
    func register(firstName: String, surname: String, email: String, password: String, consentGivenAt: Date) throws {
        // 1. Validate password strength
        guard isPasswordValid(password) else {
            throw AuthError.weakPassword
        }
        
        // 2. Check if user already exists
        if userRepository.fetchByEmail(email: email) != nil {
            throw AuthError.userAlreadyExists
        }
        
        // 3. Generate unique salt
        let salt = generateSalt()
        
        // 4. Hash password
        let passwordHash = hashPassword(password, salt: salt)
        
        // 5. Save to Keychain
        let saltKey = keychainKey(for: .salt, email: email)
        let hashKey = keychainKey(for: .hash, email: email)
        
        guard keychainService.save(key: saltKey, value: salt) else {
            throw AuthError.keychainError("Failed to save password salt")
        }
        
        guard keychainService.save(key: hashKey, value: passwordHash) else {
            // Rollback: delete salt if hash save fails
            keychainService.delete(key: saltKey)
            throw AuthError.keychainError("Failed to save password hash")
        }
        
        // 6. Create User in Core Data
        let user = User(
            firstName: firstName,
            surname: surname,
            email: email,
            consentGivenAt: consentGivenAt
        )
        
        do {
            userRepository.save(user: user)
        } catch {
            // Rollback: delete credentials if user save fails
            keychainService.delete(key: saltKey)
            keychainService.delete(key: hashKey)
            throw error
        }
        
        // 7. Update session
        updateSession(userID: user.id)
        userDefaults.set(email, forKey: SessionKey.lastSignedInEmail)

    }
    
    func lastSignedInEmail() -> String? {
        userDefaults.string(forKey: SessionKey.lastSignedInEmail)
    }

    
    //  - Sign In
    
    func signIn(email: String, password: String) throws {
        // 1. Fetch user
        guard let user = userRepository.fetchByEmail(email: email) else {
            throw AuthError.invalidCredentials
        }
        
        // 2. Retrieve salt from Keychain
        let saltKey = keychainKey(for: .salt, email: email)
        guard let salt = keychainService.retrieve(key: saltKey) else {
            throw AuthError.keychainError("Failed to retrieve password salt")
        }
        
        // 3. Retrieve stored hash from Keychain
        let hashKey = keychainKey(for: .hash, email: email)
        guard let storedHash = keychainService.retrieve(key: hashKey) else {
            throw AuthError.keychainError("Failed to retrieve password hash")
        }
        
        // 4. Hash input password
        let inputHash = hashPassword(password, salt: salt)
        
        // 5. Compare hashes (timing-safe comparison)
        guard inputHash.compare(storedHash, options: .literal) == .orderedSame else {
            throw AuthError.invalidCredentials
        }
        
        // 6. Update session
        updateSession(userID: user.id)
    }
    
    // - Reset Password
    // Called only after the caller (ForgotPasswordViewModel) has already
    // confirmed device ownership via a successful biometric prompt.
    //since there's no backend/email service to verify identity through, biometric
    // confirmation is what stands in for "prove you're allowed to do this"
    // in place of the old password, which is exactly what's been forgotten.
    func resetPassword(email: String, newPassword: String) throws {
        guard userRepository.fetchByEmail(email: email) != nil else {
            throw AuthError.invalidCredentials
        }

        guard isPasswordValid(newPassword) else {
            throw AuthError.weakPassword
        }

        let salt = generateSalt()
        let passwordHash = hashPassword(newPassword, salt: salt)

        let saltKey = keychainKey(for: .salt, email: email)
        let hashKey = keychainKey(for: .hash, email: email)

        // save(key:) deletes any existing entry before adding the new one,
        // so this safely overwrites the old salt/hash rather than failing
        // on a duplicate-item error.
        guard keychainService.save(key: saltKey, value: salt) else {
            throw AuthError.keychainError("Failed to save new password salt")
        }
        guard keychainService.save(key: hashKey, value: passwordHash) else {
            throw AuthError.keychainError("Failed to save new password hash")
        }
    }

    // - Biometric Sign In
    
    func biometricSignIn(email: String) async throws {
        // 1. Check biometric availability
        guard biometricService.isAvailable else {
            throw AuthError.biometricNotAvailable
        }
        
        // 2. Verify user exists
        guard let user = userRepository.fetchByEmail(email: email) else {
            throw AuthError.invalidCredentials
        }
        
        // 3. Trigger biometric authentication
        let biometricType = biometricService.biometricType
        let reason = "Sign in to MedMonitor using \(biometricType)"
        
        do {
            _ = try await biometricService.authenticate(reason: reason)
        } catch {
            // Re-throw biometric errors as-is
            throw error
        }
        
        // 4. Update session on success
        updateSession(userID: user.id)
    }
    
    //  - Session Management
    
    func isSessionValid() -> Bool {
        // 1. Retrieve last active date
        guard let lastActiveDate = userDefaults.object(forKey: SessionKey.lastActiveDate) as? Date else {
            return false
        }
        
        // 2. Calculate elapsed time
        let elapsed = Date().timeIntervalSince(lastActiveDate)
        
        // 3. Check timeout (5 minutes)
        return elapsed < SessionTimeout.seconds
    }
    
    func signOut() {
        // Clear session data
        userDefaults.removeObject(forKey: SessionKey.lastActiveDate)
        userDefaults.removeObject(forKey: SessionKey.currentUserID)
    }

    // Extends the session for the currently signed-in user. Called when the
    // app returns to the foreground while the session is still valid, so
    // active use doesn't get cut off mid-session by the 5-minute timeout.
    func recordActivity() {
        guard let userID = currentUserId() else { return }
        updateSession(userID: userID)
    }

    // Returns the currently signed-in user's ID, or nil if no session is active. This was needed for debug purposes.
    func currentUserId() -> UUID? {
        guard let uuidString = userDefaults.string(forKey: SessionKey.currentUserID) else {
            return nil
        }
        return UUID(uuidString: uuidString)
    }
    
    //  - Private Helpers
    
    // Generates a random 32-byte salt for password hashing
    private func generateSalt() -> String {
        let saltKey = SymmetricKey(size: .bits256)
        let saltData = saltKey.withUnsafeBytes { Data($0) }
        return saltData.base64EncodedString()
    }
    
    // Hashes a password using HMAC-SHA256 with the provided salt
    private func hashPassword(_ password: String, salt: String) -> String {
        guard let passwordData = password.data(using: .utf8),
              let saltData = Data(base64Encoded: salt) else {
            fatalError("Failed to convert password or salt to data")
        }
        
        let saltKey = SymmetricKey(data: saltData)
        let hash = HMAC<SHA256>.authenticationCode(for: passwordData, using: saltKey)
        return Data(hash).base64EncodedString()
    }
    
    // Validates password strength requirements
    private func isPasswordValid(_ password: String) -> Bool {
        // Min 8 characters
        guard password.count >= 8 else { return false }
        
        // At least 1 uppercase letter
        let uppercasePattern = ".*[A-Z]+.*"
        guard password.range(of: uppercasePattern, options: .regularExpression) != nil else {
            return false
        }
        
        // At least 1 lowercase letter
        let lowercasePattern = ".*[a-z]+.*"
        guard password.range(of: lowercasePattern, options: .regularExpression) != nil else {
            return false
        }
        
        // At least 1 number
        let digitPattern = ".*[0-9]+.*"
        guard password.range(of: digitPattern, options: .regularExpression) != nil else {
            return false
        }
        
        return true
    }
    
    // Updates the session timestamp and stores the current user ID
    private func updateSession(userID: UUID) {
        userDefaults.set(Date(), forKey: SessionKey.lastActiveDate)
        userDefaults.set(userID.uuidString, forKey: SessionKey.currentUserID)
    }
    
    // Generates email-specific Keychain keys
    private func keychainKey(for type: CredentialType, email: String) -> String {
        switch type {
        case .salt:
            return "com.medmonitor.passwordSalt.\(email)"
        case .hash:
            return "com.medmonitor.passwordHash.\(email)"
        }
    }
    
    private enum CredentialType {
        case salt
        case hash
    }
}
