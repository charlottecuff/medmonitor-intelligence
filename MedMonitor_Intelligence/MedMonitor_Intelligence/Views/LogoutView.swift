//
//  LogoutView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 19/04/2026.
//

import SwiftUI

struct LogoutView: View {
    @EnvironmentObject var container: DependencyContainer
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                MedMonitorBackgroundPill()
                
                // Content
                VStack(spacing: 30) {
                    Spacer()
                    
                    // Glass panel with logo and buttons
                    VStack(spacing: 20) {
                        // Logo inside panel
                        Image("FullLogoWhite")
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: 250, maxHeight: 150)
                            .padding(.top, 30)
                        
                        Spacer()
                        
                        // Sign In Button (Pink)
                        NavigationLink(destination: SignInView(authService: container.authService, biometricService: container.biometricService)) {
                                
                            Text("Sign In")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 55)
                                .background(
                                    Color(red: 0.94, green: 0.26, blue: 0.47)
                                )
                                .cornerRadius(30)
                        }
                        .padding(.horizontal, 30)
                        
                        // Register Button (Blue)
                        NavigationLink(destination: RegisterView(authService: container.authService)) {
                            Text("Register")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 55)
                                .background(
                                    Color(red: 0.2, green: 0.5, blue: 0.85)
                                )
                                .cornerRadius(30)
                        }
                        .padding(.horizontal, 30)
                        .padding(.bottom, 30)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 350)
                    .background(
                        .ultraThinMaterial,
                        in: RoundedRectangle(cornerRadius: 30)
                    )
                    .padding(.horizontal, 40)
                    
                    Spacer()
                }
            }
            
        }
    }
}

#Preview {
    LogoutView()
        .environmentObject(DependencyContainer.shared)
}

