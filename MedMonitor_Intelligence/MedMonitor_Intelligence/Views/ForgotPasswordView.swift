//
//  ForgotPasswordView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 02/08/2026.
//

import SwiftUI

struct ForgotPasswordView: View {
    @StateObject private var viewModel: ForgotPasswordViewModel
    @Environment(\.dismiss) private var dismiss

    init(authService: AuthServiceProtocol, biometricService: BiometricServiceProtocol) {
        _viewModel = StateObject(wrappedValue: ForgotPasswordViewModel(
            authService: authService,
            biometricService: biometricService
        ))
    }

    var body: some View {
        ZStack {
            MedMonitorGradientBackground()
                .ignoresSafeArea()

            VStack(spacing: 30) {
                Image("LogoSymbol")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 160, maxHeight: 160)
                    .padding(.top, 60)

                VStack(alignment: .leading, spacing: 16) {
                    Text("Reset Password")
                        .medMonitorFont(size: 22, weight: .bold)
                        .foregroundColor(.white)

                    if !viewModel.isVerified {
                        Text("MedMonitor doesn't use email, so we verify it's really you with \(viewModel.biometricTypeName.isEmpty ? "Face ID/Touch ID" : viewModel.biometricTypeName) instead.")
                            .font(.footnote)
                            .foregroundColor(.white.opacity(0.8))

                        Text("Email Address")
                            .medMonitorFont(size: 18, weight: .medium)
                            .foregroundColor(.white)

                        MedMonitorPlaceholderTextField(placeholder: "MedMonitor@email.com", text: $viewModel.email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)

                        Button(action: { Task { await viewModel.verifyIdentity() } }) {
                            if viewModel.isLoading {
                                ProgressView()
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                            } else {
                                HStack {
                                    Image(systemName: "faceid")
                                    Text("Verify with \(viewModel.biometricTypeName.isEmpty ? "Biometrics" : viewModel.biometricTypeName)")
                                        .medMonitorFont(size: 16, weight: .semibold)
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color(red: 219/255, green: 31/255, blue: 108/255))
                                .cornerRadius(30)
                            }
                        }
                        .disabled(viewModel.isLoading)
                    } else if !viewModel.isResetComplete {
                        Label("Identity verified", systemImage: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.subheadline)

                        Text("New Password")
                            .medMonitorFont(size: 18, weight: .medium)
                            .foregroundColor(.white)
                        MedMonitorPlaceholderTextField(placeholder: "••••••••••", text: $viewModel.newPassword, isSecure: true, accessibilityId: "newPassword")

                        Text("Confirm New Password")
                            .medMonitorFont(size: 18, weight: .medium)
                            .foregroundColor(.white)
                        MedMonitorPlaceholderTextField(placeholder: "••••••••••", text: $viewModel.confirmPassword, isSecure: true, accessibilityId: "confirmNewPassword")

                        Button(action: { viewModel.resetPassword() }) {
                            Text("Set New Password")
                                .medMonitorFont(size: 18, weight: .semibold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color(red: 0/255, green: 94/255, blue: 184/255))
                                .cornerRadius(30)
                        }
                    } else {
                        Label("Password updated", systemImage: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.headline)

                        Text("You can now sign in with your new password.")
                            .font(.footnote)
                            .foregroundColor(.white.opacity(0.8))

                        Button(action: { dismiss() }) {
                            Text("Done")
                                .medMonitorFont(size: 18, weight: .semibold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color(red: 0/255, green: 94/255, blue: 184/255))
                                .cornerRadius(30)
                        }
                    }

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                .padding(24)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 30))
                .padding(.horizontal, 40)

                Spacer()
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

    ForgotPasswordView(authService: mockAuthService, biometricService: mockBiometric)
}
