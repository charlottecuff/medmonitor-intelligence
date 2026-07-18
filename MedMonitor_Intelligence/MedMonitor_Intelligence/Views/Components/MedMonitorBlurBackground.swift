//
//  MedMonitorBlurBackground.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 18/07/2026.
//

import SwiftUI


struct MedMonitorBlurBackground: View {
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
            GeometryReader { proxy in
                Image("BlueBlurBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .clipped()
            }
            .ignoresSafeArea()
            .opacity(0.25)
            .blendMode(.difference)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
