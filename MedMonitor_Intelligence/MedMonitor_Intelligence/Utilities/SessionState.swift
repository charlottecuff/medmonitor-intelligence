//
//  SessionState.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 03/07/2026.
//
//  Single source of truth for whether the app is showing signed-in or
//  signed-out content. Views never call authService.signOut() directly —
//  they go through here so the root view always reflects the real session.

import Foundation
import Combine

@MainActor
final class SessionState: ObservableObject {
    @Published var isSignedIn: Bool

    private let authService: AuthServiceProtocol

    init(authService: AuthServiceProtocol) {
        self.authService = authService
        self.isSignedIn = authService.isSessionValid()
    }

    func markSignedIn() {
        isSignedIn = true
    }

    func signOut() {
        authService.signOut()
        isSignedIn = false
    }
}
