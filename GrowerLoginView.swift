//
//  GrowerLoginView.swift
//  Petal
//
//  Created by SAIL on 03/01/26.
//
import SwiftUI

struct GrowerLoginView: View {
    @Binding var path: NavigationPath
    @StateObject private var viewModel = GrowerLoginViewModel()
    
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isPasswordVisible: Bool = false
    
    var body: some View {
        ZStack {
            // Background
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                
                // Card
                VStack(spacing: 28) {
                    
                    // Logo & Title
                    VStack(spacing: 12) {
                        Image(systemName: "leaf.circle.fill")
                            .resizable()
                            .frame(width: 60, height: 60)
                            .foregroundColor(.green)
                        
                        Text("Petal Reach")
                            .font(.title)
                            .fontWeight(.semibold)
                            .foregroundColor(.green)
                        
                        Text("Grower Login")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    
                    // Text Fields
                    VStack(spacing: 16) {
                        TextField("Email", text: $email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.gray.opacity(0.4), lineWidth: 1)
                            )
                        
                        HStack {
                            if isPasswordVisible {
                                TextField("Password", text: $password)
                            } else {
                                SecureField("Password", text: $password)
                            }
                            
                            Button(action: {
                                isPasswordVisible.toggle()
                            }) {
                                Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.gray.opacity(0.4), lineWidth: 1)
                        )
                    }
                    
                    // Login Button
                    Button(action: {
                        loginGrower()
                    }) {
                        HStack {
                            if viewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Login")
                                    .font(.headline)
                            }
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(12)
                    }
                    .disabled(viewModel.isLoading || email.isEmpty || password.isEmpty)
                    .opacity((email.isEmpty || password.isEmpty) ? 0.6 : 1.0)
                    
                    // Sign Up Text
                    HStack(spacing: 4) {
                        Text("Don't have an account?")
                            .foregroundColor(.gray)
                        
                        Button(action: {
                            path.append(AppRoute.growercreate)
                        }) {
                            Text("Sign Up")
                                .fontWeight(.semibold)
                                .foregroundColor(.green)
                        }
                    }
                }
                .padding(32)
                .background(Color.white)
                .cornerRadius(24)
                .shadow(color: Color.black.opacity(0.1), radius: 12, x: 0, y: 6)
                .padding(.horizontal, 24)
                
                Spacer()
            }
        }
        .alert("Login", isPresented: $viewModel.showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "An error occurred")
        }
    }
    
    private func loginGrower() {
        viewModel.login(email: email, password: password) { success, message, growerId in
            if success {
                // Save grower ID to UserDefaults for later use
                if let growerId = growerId {
                    UserDefaults.standard.set(growerId, forKey: "grower_id")
                }
                // Navigate to grower home
                path.append(AppRoute.growerhome)
            }
        }
    }
}
