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

    // Re-checks the 5-minute timeout. Called when the app returns to the
    // foreground — isSignedIn is otherwise only ever set once, at launch,
    // so without this a session never actually expires while the app
    // stays installed and backgrounded.
    func refreshSessionStatus() {
        guard isSignedIn else { return }
        if authService.isSessionValid() {
            authService.recordActivity()
        } else {
            isSignedIn = false
        }
    }

    func signOut() {
        authService.signOut()
        isSignedIn = false
    }
}
