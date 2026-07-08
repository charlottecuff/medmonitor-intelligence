//
//  RegisterView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 14/04/2026.
//

import SwiftUI

struct RegisterView: View {
    @StateObject private var viewModel: RegisterViewModel

    init(authService: AuthServiceProtocol) {
        _viewModel = StateObject(wrappedValue: RegisterViewModel(authService: authService))
    }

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

                        TextField("John", text: $viewModel.firstName)
                            .autocorrectionDisabled()
                            .padding()
                            .frame(height: 50)
                            .background(Color.white)
                            .cornerRadius(12)

                        // Surname field
                        Text("Surname")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white)

                        TextField("Smith", text: $viewModel.surname)
                            .autocorrectionDisabled()
                            .padding()
                            .frame(height: 50)
                            .background(Color.white)
                            .cornerRadius(12)

                        // Email field
                        Text("Email Address")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white)

                        TextField("MedMonitor@email.com", text: $viewModel.email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .autocorrectionDisabled()
                            .padding()
                            .frame(height: 50)
                            .background(Color.white)
                            .cornerRadius(12)

                        if let emailError = viewModel.emailError {
                            Text(emailError)
                                .font(.caption)
                                .foregroundColor(.red)
                        }

                        // Password field
                        Text("Password")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white)

                        SecureField("••••••••••", text: $viewModel.password)
                            .padding()
                            .frame(height: 50)
                            .background(Color.white)
                            .cornerRadius(12)

                        if let passwordError = viewModel.passwordError {
                            Text(passwordError)
                                .font(.caption)
                                .foregroundColor(.red)
                        }

                        // Confirm Password field
                        Text("Confirm Password")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white)

                        SecureField("••••••••••", text: $viewModel.confirmPassword)
                            .padding()
                            .frame(height: 50)
                            .background(Color.white)
                            .cornerRadius(12)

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
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 55)
                            }
                        }
                        .background(Color(red: 0.2, green: 0.5, blue: 0.85))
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
