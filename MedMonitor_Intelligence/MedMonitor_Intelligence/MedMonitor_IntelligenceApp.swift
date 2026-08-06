//
//  MedMonitor_IntelligenceApp.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 17/02/2026.
//

import SwiftUI

@main
struct MedMonitor_IntelligenceApp: App {
    @StateObject private var container = DependencyContainer.shared
    @StateObject private var session = SessionState(authService: DependencyContainer.shared.authService)
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            SessionSwitchView()
                            .environmentObject(container)
                            .environmentObject(session)
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                session.refreshSessionStatus()
            }
        }
    }
}

