//
//  MedMonitorGradientBackground.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 20/07/2026.
//

import Foundation
import SwiftUI

struct MedMonitorGradientBackground: View {
    var body: some View {
        ZStack {
            //Blue gradient background
            LinearGradient(
                gradient: Gradient(colors: [
                    //        BLUE
                    Color(red: 0.4, green: 0.7, blue: 1.0),           // Light blue top
                    Color(red: 0.3, green: 0.6, blue: 0.95),          // Medium blue
                    Color(red: 0/255, green: 94/255, blue: 184/255)   // gark blue bottom
                    
                    //        GREEN
                    //Color(red: 125/255,green: 219/255, blue: 145/255),  // pale green
                    //Color(red: 87/255, green: 153/255, blue: 101/255),  // medium green
                    //Color(red: 41/255,green: 84/255, blue: 50/255)      // dark green
                    
                    //        PURPLE
                    //Color(red: 219/255,green: 31/255, blue: 108/255),    // Light  purple top
                    //Color(red: 178/255,green: 31/255, blue: 219/255),    // Medium purple
                    //Color(red: 0/255, green: 94/255, blue: 184/255)       // dark purple bottom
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
