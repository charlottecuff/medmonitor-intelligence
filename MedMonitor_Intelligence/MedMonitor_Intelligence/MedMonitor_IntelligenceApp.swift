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

    var body: some Scene {
        WindowGroup {
            SessionSwitchView()
                            .environmentObject(container)
                            .environmentObject(session)
        }
    }
}

