//
//  SignInView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 14/04/2026.
//

import SwiftUI

struct SignInView: View {
    @State private var email: String = ""
    @State private var password: String = ""
    
    var body: some View {
        ZStack {
            // Background
            MedMonitorBackgroundPill()
            
            VStack(spacing: 30) {
                
                // Logo above panel
                Image("LogoSymbol")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 220, maxHeight: 220)
                    .padding(.top, 60)
                
                // Glass panel
                VStack(alignment: .leading, spacing: 16) {
                    
                    // Email field
                    Text("Email Address")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white)
                    
                    TextField("MedMonitor@email.com", text: $email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                        .padding()
                        .frame(height: 50)
                        .background(Color.white)
                        .cornerRadius(12)
                    
                    // Password field
                    Text("Password")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white)
                    
                    SecureField("••••••••••", text: $password)
                        .padding()
                        .frame(height: 50)
                        .background(Color.white)
                        .cornerRadius(12)
                    
                    // Sign In Button (Pink)
                    Button(action: {
                        // Handle sign in
                    }) {
                        Text("Sign In")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 55)
                            .background(Color(red: 0.94, green: 0.26, blue: 0.47))
                            .cornerRadius(30)
                    }
                    .padding(.top, 8)
                    
                    // Forgot password & Register links
                    HStack {
                        Button(action: {
                            // Handle forgot password
                        }) {
                            Text("Forgot password?")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                                .underline()
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            // Navigate to Register
                        }) {
                            Text("Register")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(.white)
                                .underline()
                        }
                    }
                    .padding(.bottom, 10)
                }
                .padding(24)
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

#Preview {
    SignInView()
}
