import SwiftUI

struct LoginPageView: View {
    @State private var email = "hill@gmail.com"
    @State private var password = "123456"
    @State private var showPassword = false
    @Binding var path: NavigationPath
    
    @StateObject var viewModel = LoginViewModel()
    
    @AppStorage("userEmail") var userEmail: String = ""

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack {
                Spacer()

                VStack(spacing: 20) {

                    // Logo + Title
                    VStack(spacing: 12) {
                        Image("petal_flower")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 60, height: 60)

                        Text("Petal Reach")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .foregroundColor(.green)
                    }

                    // Email
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.gray.opacity(0.3))
                        )

                    // Password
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
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.3))
                    )

                    // Login Button
                    Button {
                     
                        
                        viewModel.login(
                            email: email,
                            password: password
                        ) { success, message in
                            if success == true {
                                print("Success:", message)
                                userEmail = email
                                path.append(AppRoute.homeview)
                            } else {
                                print("Error:", message)
                                
                            }
                        }

                        
                    } label: {
                        Text("Login")
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .cornerRadius(12)
                    }

                    // Sign Up
                    HStack {
                        Text("Don't have an account?")
                            .foregroundColor(.gray)

                        Button("Sign Up") {
                            path.append(AppRoute.createaccount)
                        }
                        .foregroundColor(.green)
                        .fontWeight(.semibold)
                    }
                    .font(.footnote)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(24)
                .shadow(radius: 12)
                .padding(.horizontal, 24)

                Spacer()
            }
        }
    }
}
