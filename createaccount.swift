import SwiftUI
import Combine
// MARK: - View
struct CreateAccountView: View {

    @State private var fullName = ""
    @State private var phone = ""
    @State private var email = ""
    @State private var password = ""

    @StateObject private var viewModel = SignupViewModel()
    @Binding var path: NavigationPath

    var body: some View {
        VStack(spacing: 16) {

            TextField("Full Name", text: $fullName)
                .textFieldStyle(.roundedBorder)

            TextField("Phone", text: $phone)
                .keyboardType(.phonePad)
                .textFieldStyle(.roundedBorder)

            TextField("Email", text: $email)
                .keyboardType(.emailAddress)
                .textFieldStyle(.roundedBorder)

            SecureField("Password", text: $password)
                .textFieldStyle(.roundedBorder)

            Button {
                guard !fullName.isEmpty,
                      !phone.isEmpty,
                      !email.isEmpty,
                      !password.isEmpty else {
                    viewModel.errorMessage = "All fields are required"
                    viewModel.showAlert = true
                    return
                }
                
                
                viewModel.signup(
                    fullName: fullName,
                    phone: phone,
                    email: email,
                    password: password
                ) { success, message in
                    if success == true {
                        print("Success:", message)
                     
                        path.append(AppRoute.selection)
                    } else {
                        print("Error:", message)
                       
                    }
                }


            } label: {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Continue")
                        .foregroundColor(.white)
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.green)
            .cornerRadius(10)

        }
        .padding()
        .alert("Message", isPresented: $viewModel.showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "Something went wrong")
        }
    }
}
