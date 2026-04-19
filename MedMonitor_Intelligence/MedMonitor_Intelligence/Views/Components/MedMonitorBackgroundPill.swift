//
//  MedMonitorBackgroundPill.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 19/04/2026.
//

import SwiftUI

struct MedMonitorBackgroundPill: View {
    var body: some View {
        ZStack {
            //Blue gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.4, green: 0.7, blue: 1.0),  // Light blue top
                    Color(red: 0.3, green: 0.6, blue: 0.95), // Medium blue
                    Color(red: 0.5, green: 0.75, blue: 1.0)  // Light blue bottom
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
               
            )
            .ignoresSafeArea()
            // Color(red: 0.3, green: 0.6, blue: 0.95)
            //       .ignoresSafeArea()
            Image("BackgroundBeach")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .opacity(0.25)
                .blendMode(.difference)
            Image("BackgroundPill")
                .resizable()
                .scaledToFill()
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                .clipped() 
                .contrast(1.5)
                .brightness(0.1)
                .saturation(1.2)
                .ignoresSafeArea()
                .opacity(0.25)
            }
        }
    }


#Preview {
    MedMonitorBackgroundPill()
}
