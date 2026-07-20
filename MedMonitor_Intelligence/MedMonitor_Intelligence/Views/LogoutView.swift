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
                //MedMonitorBackgroundPill()
                MedMonitorGradientBackground()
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
                                    Color(red: 219/225, green: 31/255, blue: 108/255)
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
                                    //Color(red: 0.2, green: 0.5, blue: 0.85)
                                    Color(red: 0/255, green: 94/255, blue: 184/255)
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

