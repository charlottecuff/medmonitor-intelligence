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

            //GeometryReader { proxy in
                //Image("BlueBlurBackground")
                    //.resizable()
                    //.scaledToFill()
                    //.frame(width: proxy.size.width, height: proxy.size.height)
                    //.clipped()
            //}
            //.ignoresSafeArea()
            //.opacity(0.25)
            //.blendMode(.difference)

            // Pill accent, softly blurred at the bottom of the screen
            VStack {
                Spacer()
                Image("BackgroundPill")
                    //.resizable()
                    //.scaledToFit()
                    //.frame(height: 220)
                    //.blur(radius: 30)
                    //.opacity(0.8)
                    //.offset(y: 60)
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
            .ignoresSafeArea()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
