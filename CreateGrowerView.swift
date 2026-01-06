//
//  CreateGrowerView.swift
//  PetalReach
//
//  Created by SAIL on 03/01/26.
//

import SwiftUI

struct CreateGrowerView: View {
    
    @Binding var path: NavigationPath
    @StateObject private var viewModel = CreateGrowerViewModel()
    
    @State private var fullName = ""
    @State private var phone = ""
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    
    // Local validation alert
    @State private var showValidationAlert = false
    @State private var validationMessage = ""
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                
                VStack(spacing: 20) {
                    
                    // Logo & App Name
                    VStack(spacing: 8) {
                        Image(systemName: "leaf.circle.fill")
                            .resizable()
                            .frame(width: 55, height: 55)
                            .foregroundColor(.green)
                        
                        Text("Petal Reach")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.green)
                    }
                    
                    // Title
                    Text("Create Grower Account")
                        .font(.headline)
                    
                    // Input Fields
                    Group {
                        TextField("Full Name", text: $fullName)
                            .textContentType(.name)
                            .autocapitalization(.words)
                        
                        TextField("Phone Number", text: $phone)
                            .textContentType(.telephoneNumber)
                            .keyboardType(.phonePad)
                        
                        TextField("Email", text: $email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                        
                        HStack {
                            if showPassword {
                                TextField("Password", text: $password)
                            } else {
                                SecureField("Password", text: $password)
                            }
                            
                            Button {
                                showPassword.toggle()
                            } label: {
                                Image(systemName: showPassword ? "eye.slash" : "eye")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gray.opacity(0.4))
                    )
                    
                    // Continue (Signup) Button
                    Button {
                        createAccount()
                    } label: {
                        if viewModel.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.green)
                                .cornerRadius(12)
                        } else {
                            Text("Continue")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.green)
                                .foregroundColor(.white)
                                .cornerRadius(12)
                        }
                    }
                    .disabled(viewModel.isLoading)
                    
                    // Login Button
                    HStack(spacing: 4) {
                        Text("Already have an account?")
                            .foregroundColor(.gray)
                        
                        Button {
                            path.append(AppRoute.loginview)
                        } label: {
                            Text("Login")
                                .fontWeight(.semibold)
                                .foregroundColor(.green)
                        }
                    }
                }
                .padding(28)
                .background(Color.white)
                .cornerRadius(22)
                .shadow(radius: 10)
                .padding(.horizontal, 24)
                
                Spacer()
            }
        }
        .alert("Message", isPresented: $viewModel.showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "Something went wrong")
        }
        .alert("Validation Error", isPresented: $showValidationAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(validationMessage)
        }
    }
    
    // MARK: - Create Account
    private func createAccount() {
        // Validate fields - trim whitespace
        let trimmedFullName = fullName.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPhone = phone.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedFullName.isEmpty || trimmedPhone.isEmpty || trimmedEmail.isEmpty || trimmedPassword.isEmpty {
            validationMessage = "All fields are required"
            showValidationAlert = true
            return
        }
        
        // All fields are filled, proceed with API call
        viewModel.createGrowerAccount(
            fullName: trimmedFullName,
            phone: trimmedPhone,
            email: trimmedEmail,
            password: trimmedPassword
        ) { success, message in
            if success {
                // Navigate to grower home on success
                path.append(AppRoute.growerhome)
            }
            // Error is handled by viewModel.showAlert
        }
    }
}
