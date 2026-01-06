import SwiftUI

struct EditProfileView: View {

    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""

    @Binding var path: NavigationPath

    @StateObject private var viewModel = EditProfileViewModel()
    
    // Load existing data on appear
    private func loadExistingData() {
        name = UserDefaults.standard.string(forKey: EditProfileViewModel.nameKey) ?? ""
        email = UserDefaults.standard.string(forKey: EditProfileViewModel.emailKey) ?? ""
        phone = UserDefaults.standard.string(forKey: EditProfileViewModel.phoneKey) ?? ""
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // MARK: - Edit Profile Card
                VStack(alignment: .leading, spacing: 20) {

                    Text("Edit Profile")
                        .font(.headline)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Name")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        TextField("Name", text: $name)
                            .padding(.vertical, 8)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Email")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        TextField("Email", text: $email)
                            .keyboardType(.emailAddress)
                            .padding(.vertical, 8)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Phone Number")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        TextField("Phone", text: $phone)
                            .keyboardType(.numberPad)
                            .padding(.vertical, 8)
                    }

                    // MARK: - Buttons
                    HStack(spacing: 12) {

                        Button {
                            viewModel.saveProfile(
                                name: name,
                                email: email,
                                phone: phone
                            ) { success, message in
                                if success {
                                    print("Success:", message)
                                    // Go back to profile
                                    path.removeLast()
                                } else {
                                    print("Error:", message)
                                }
                            }
                        } label: {
                            Text("Save Changes")
                                .foregroundColor(.white)
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(12)
                        }

                        Button {
                            path.append(AppRoute.profileview)
                        } label: {
                            Text("Cancel")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.4))
                                )
                        }
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16)
                .padding(.horizontal)
            }
        }
        .background(Color(.systemGroupedBackground))
        .onAppear {
            loadExistingData()
        }
        .alert("Error",
               isPresented: $viewModel.showAlert,
               actions: {
                   Button("OK", role: .cancel) { }
               },
               message: {
                   Text(viewModel.errorMessage ?? "")
               })
    }
}
