import SwiftUI

struct CreateView: View {
    
    @Binding var path: NavigationPath
    
    @State private var fullName = ""
    @State private var phone = ""
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    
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
                    Text("Create Account")
                        .font(.headline)
                    
                    // Input Fields
                    Group {
                        TextField("Full Name", text: $fullName)
                        TextField("Phone Number", text: $phone)
                        TextField("Email", text: $email)
                        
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
                        // Signup success → go to home
                        path.append(AppRoute.growerhome)
                    } label: {
                        Text("Continue")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    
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
    }
}
