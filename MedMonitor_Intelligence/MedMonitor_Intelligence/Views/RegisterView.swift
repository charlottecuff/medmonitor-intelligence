//
//  RegisterView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 14/04/2026.
//

import SwiftUI

struct RegisterView: View {
    @State private var firstName: String = ""
    @State private var surname: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    
    var body: some View {
        ZStack {
            // Background
            MedMonitorBackgroundPill()
            
            ScrollView {
                VStack(spacing: 20) {
                    
                    // Full logo at top
                    Image("LogoWordsWhite")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 280, maxHeight: 100)
                        .padding(.top, 60)
                    
                    // Glass panel
                    VStack(alignment: .leading, spacing: 14) {
                        
                        // Name field
                        Text("Name")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white)
                        
                        TextField("John", text: $firstName)
                            .autocorrectionDisabled()
                            .padding()
                            .frame(height: 50)
                            .background(Color.white)
                            .cornerRadius(12)
                        
                        // Surname field
                        Text("Surname")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white)
                        
                        TextField("Smith", text: $surname)
                            .autocorrectionDisabled()
                            .padding()
                            .frame(height: 50)
                            .background(Color.white)
                            .cornerRadius(12)
                        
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
                        
                        // Confirm Password field
                        Text("Confirm Password")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white)
                        
                        SecureField("••••••••••", text: $confirmPassword)
                            .padding()
                            .frame(height: 50)
                            .background(Color.white)
                            .cornerRadius(12)
                        
                        // Done Button (Blue)
                        Button(action: {
                            // Handle registration
                        }) {
                            Text("Done")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 55)
                                .background(Color(red: 0.2, green: 0.5, blue: 0.85))
                                .cornerRadius(30)
                        }
                        .padding(.top, 8)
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
}

#Preview {
    RegisterView()
}
