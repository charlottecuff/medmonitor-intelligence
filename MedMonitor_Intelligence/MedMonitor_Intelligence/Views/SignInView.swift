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
    @State private var showingForgotPassword = false
    @StateObject private var viewModel: AuthViewModel
    @EnvironmentObject var session: SessionState

    private let authService: AuthServiceProtocol
    private let biometricService: BiometricServiceProtocol

    init(authService: AuthServiceProtocol, biometricService: BiometricServiceProtocol) {
        self.authService = authService
        self.biometricService = biometricService
        _viewModel = StateObject(wrappedValue: AuthViewModel(
            authService: authService,
            biometricService: biometricService
        ))
    }
    
    var body: some View {
        ZStack {
            // Background
            //MedMonitorBackgroundPill()
            MedMonitorGradientBackground()
            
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
                        .medMonitorFont(size: 18, weight: .medium)
                        .foregroundColor(.white)
                    
                    //TextField("medmonitor@example.com", text: $viewModel.email)
                        //.keyboardType(.emailAddress)
                        //.autocapitalization(.none)
                        //.autocorrectionDisabled()
                        //.padding()
                        //.frame(height: 50)
                        //.background(Color.white)
                        //.foregroundColor(.black)
                        //.cornerRadius(12)
                    MedMonitorPlaceholderTextField(placeholder: "MedMonitor@email.com", text: $viewModel.email)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    
                    // Password field
                    // Password field
                    Text("Password")
                        .medMonitorFont(size: 18, weight: .medium)
                        .foregroundColor(.white)
                    
                    MedMonitorPlaceholderTextField(placeholder: "••••••••••", text: $viewModel.password, isSecure: true)

                    
                    //SecureField("password", text: $viewModel.password)
                        //.padding()
                        //.frame(height: 50)
                        //.background(Color.white)
                        //.foregroundColor(Color.black)
                        //.cornerRadius(12)
                    
                    // Sign In Button (Pink)
                    Button(action: { viewModel.signIn() }) {
                        if viewModel.isLoading {
                            ProgressView()
                        } else {
                            Text("Sign In")
                                .medMonitorFont(size: 18, weight: .semibold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 55)
                                .background(
                                    Color(red: 219/225, green: 31/255, blue: 108/255)
                                )
                                .cornerRadius(30)
                        }
                    }
                    .padding(.top, 8)

                    // Biometric sign-in (Face ID / Touch ID) — only shown if
                    // the device actually supports it, and only usable once
                    // the user has typed in which account to unlock.
                    if viewModel.showBiometricOption {
                        Button {
                            Task { await viewModel.biometricSignIn() }
                        } label: {
                            HStack {
                                Image(systemName: viewModel.biometricIconName)
                                Text("Sign in with \(viewModel.biometricTypeName)")
                                    .medMonitorFont(size: 16, weight: .semibold)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.white.opacity(0.15))
                            .cornerRadius(30)
                        }
                        .disabled(viewModel.email.isEmpty || viewModel.isLoading)
                        .padding(.top, 4)
                    }

                    // Forgot password & Register links
                    HStack {
                        Button(action: { showingForgotPassword = true }) {
                            Text("Forgot password?")
                                .medMonitorFont(size: 18, weight: .semibold)
                                .foregroundColor(Color(red: 0/255, green: 94/255, blue: 184/255))
                                .underline()
                        }

                        Spacer()

                        NavigationLink(destination: RegisterView(authService: authService)) {
                            Text("Register")
                                .medMonitorFont(size: 18, weight: .semibold)
                                .foregroundColor(Color(red: 0/255, green: 94/255, blue: 184/255))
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
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .onChange(of: viewModel.isSignedIn) { _, signedIn in
            if signedIn {
                session.markSignedIn()
            }
        }
        .onAppear {
            if viewModel.email.isEmpty {
                viewModel.prefillLastSignedInEmail()
            }
        }
        .sheet(isPresented: $showingForgotPassword) {
            ForgotPasswordView(authService: authService, biometricService: biometricService)
        }
    }
}

#Preview {
    // Create mock services for preview
    let mockKeychain = KeychainManager()
    let mockBiometric = BiometricAuthService()
    let mockPersistence = PersistenceService(inMemory: true)
    let mockUserRepo = UserRepository(persistenceService: mockPersistence)
    let mockAuthService = AuthenticationService(
        keychainService: mockKeychain,
        biometricService: mockBiometric,
        userRepository: mockUserRepo
    )
    
    return SignInView(
        authService: mockAuthService,
        biometricService: mockBiometric
    )
}
