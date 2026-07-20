//
//  MedMonitorTitleBar.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 19/07/2026.
//
//  Reusable title header carrying the app's blue theme. Meant to be placed
//  at the top of a screen's body (e.g. as the first item in a VStack, above
//  the scrollable content) so every screen shares the same look without
//  relying on NavigationStack's toolbar APIs.

import SwiftUI

struct MedMonitorTitleBar: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.title2)
            .fontWeight(.bold)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.top, 60)
            .padding(.bottom, 20)
            .background(
                LinearGradient(
                    colors: [
                        Color(red: 0.3, green: 0.6, blue: 0.95),
                        Color(red: 0.4, green: 0.7, blue: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .ignoresSafeArea(edges: .top)
    }
}

#Preview {
    MedMonitorTitleBar(title: "CVD Risk Assessment")
}
