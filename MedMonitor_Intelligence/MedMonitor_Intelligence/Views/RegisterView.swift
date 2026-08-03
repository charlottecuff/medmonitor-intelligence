//
//  RegisterView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 14/04/2026.
//

import SwiftUI

struct RegisterView: View {
    @StateObject private var viewModel: RegisterViewModel
    @EnvironmentObject var session: SessionState

    init(authService: AuthServiceProtocol) {
        _viewModel = StateObject(wrappedValue: RegisterViewModel(authService: authService))
    }

    var body: some View {
        ZStack {
            // Background
            //MedMonitorBackgroundPill()
            MedMonitorGradientBackground()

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
                            .medMonitorFont(size: 18, weight: .medium)
                            .foregroundColor(.white)
                        
                        MedMonitorPlaceholderTextField(placeholder: "John", text: $viewModel.firstName)
                        
                        // Surname field
                        Text("Surname")
                            .medMonitorFont(size: 18, weight: .medium)
                            .foregroundColor(.white)
                        
                        MedMonitorPlaceholderTextField(placeholder: "Smith", text: $viewModel.surname)
                        
                        // Email field
                        Text("Email Address")
                            .medMonitorFont(size: 18, weight: .medium)
                            .foregroundColor(.white)
                        
                        MedMonitorPlaceholderTextField(placeholder: "MedMonitor@email.com", text: $viewModel.email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                        
                        if let emailError = viewModel.emailError {
                            Text(emailError)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                        
                        // Password field
                        Text("Password")
                            .medMonitorFont(size: 18, weight: .medium)
                            .foregroundColor(.white)
                        
                        MedMonitorPlaceholderTextField(placeholder: "••••••••••", text: $viewModel.password, isSecure: true, accessibilityId: "password")


                        if let passwordError = viewModel.passwordError {
                            Text(passwordError)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                        
                        // Confirm Password field
                        Text("Confirm Password")
                            .medMonitorFont(size: 18, weight: .medium)
                            .foregroundColor(.white)
                        
                        MedMonitorPlaceholderTextField(placeholder: "••••••••••", text: $viewModel.confirmPassword, isSecure: true, accessibilityId: "confirmPassword")
                        
                        if let confirmPasswordError = viewModel.confirmPasswordError {
                            Text(confirmPasswordError)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                        
                        // Data processing consent (UK GDPR / Data Protection Act 2018)
                        Button(action: { viewModel.hasAcceptedConsent.toggle() }) {
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: viewModel.hasAcceptedConsent ? "checkmark.square.fill" : "square")
                                    .foregroundColor(.white)
                                Text("I agree that MedMonitor may securely store and process my health data on this device to provide risk predictions, in line with UK GDPR and the Data Protection Act 2018. My data is never shared without my explicit consent.")
                                    .font(.caption)
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.leading)
                            }
                        }
                        .padding(.top, 4)
                        .accessibilityIdentifier("consentCheckbox")

                        // General error message
                        if let errorMessage = viewModel.errorMessage {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(.red)
                                .padding(.top, 4)
                        }
                        
                        // Done Button (Blue)
                        Button(action: { viewModel.register() }) {
                            if viewModel.isLoading {
                                ProgressView()
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 55)
                            } else {
                                Text("Done")
                                    .medMonitorFont(size: 18, weight: .semibold)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 55)
                            }
                        }
                        .background(Color(red: 0/255, green: 94/255, blue: 184/255))
                        .cornerRadius(30)
                        .disabled(viewModel.isLoading)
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
                .onChange(of: viewModel.isRegistered) { _, registered in
                    if registered {
                        session.markSignedIn()
                    }
                }
            
            }
        }
    }
}

#Preview {
    let mockKeychain = KeychainManager()
    let mockBiometric = BiometricAuthService()
    let mockPersistence = PersistenceService(inMemory: true)
    let mockUserRepo = UserRepository(persistenceService: mockPersistence)
    let mockAuthService = AuthenticationService(
        keychainService: mockKeychain,
        biometricService: mockBiometric,
        userRepository: mockUserRepo
    )

    RegisterView(authService: mockAuthService)
}
