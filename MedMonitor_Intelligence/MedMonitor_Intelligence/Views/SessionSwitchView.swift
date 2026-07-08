//
//  SessionSwitchView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 07/07/2026.
//

import Foundation
import SwiftUI
import Combine

struct SessionSwitchView: View {
    @EnvironmentObject var session: SessionState

    var body: some View {
        if session.isSignedIn {
            MainMenuView()
        } else {
            LogoutView()
        }
    }
}

#Preview {
    SessionSwitchView()
        .environmentObject(DependencyContainer.shared)
        .environmentObject(SessionState(authService: DependencyContainer.shared.authService))
}
