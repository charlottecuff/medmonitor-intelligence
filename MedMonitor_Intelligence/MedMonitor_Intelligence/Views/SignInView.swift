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
    @StateObject private var viewModel: AuthViewModel
    @EnvironmentObject var session: SessionState
    
    init(authService: AuthServiceProtocol, biometricService: BiometricServiceProtocol) {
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
                        .font(.system(size: 18, weight: .medium))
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
                        .font(.system(size: 18, weight: .medium))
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
                                .font(.system(size: 18, weight: .semibold))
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
                    
                    // Forgot password & Register links
                    HStack {
                        Button(action: {
                            // Handle forgot password
                        }) {
                            Text("Forgot password?")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(Color(red: 0/255, green: 94/255, blue: 184/255))
                                .underline()
                        }
                        
                        Spacer()
                        
                        Button(action: {
                            // Navigate to Register
                        }) {
                            Text("Register")
                                .font(.system(size: 18, weight: .semibold))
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
