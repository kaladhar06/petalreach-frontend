import SwiftUI

struct ProfileView: View {
    @Binding var path: NavigationPath
    
    // Read profile data from UserDefaults
    @AppStorage("userName") private var userName: String = ""
    @AppStorage("userEmail") private var userEmail: String = ""
    @AppStorage("userPhone") private var userPhone: String = ""
    
    // Computed properties for display
    private var displayName: String {
        userName.isEmpty ? "Your Name" : userName
    }
    
    private var displayHandle: String {
        if !userEmail.isEmpty {
            return userEmail
        } else if !userPhone.isEmpty {
            return userPhone
        }
        return "Edit your profile"
    }
    
    var body: some View {
        VStack(spacing: 0) {

            ScrollView {
                VStack(spacing: 24) {

                    // MARK: - Profile Header
                    VStack(spacing: 12) {
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .frame(width: 80, height: 80)
                            .foregroundColor(.green)

                        Text(displayName)
                            .font(.title3)
                            .fontWeight(.semibold)

                        Text(displayHandle)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }

                    // MARK: - Menu List
                    VStack(spacing: 0) {
                        menuRow(icon: "cube.box", title: "Orders") {
                            path.append(AppRoute.orderjourney)
                        }

                        divider()

                        menuRow(icon: "location", title: "Address") {
                            path.append(AppRoute.addresslist)
                        }

                        divider()

                        menuRow(icon: "gearshape", title: "settings") {
                            path.append(AppRoute.settings)
                        }
                    }
                    .background(Color.white)
                    .cornerRadius(16)
                    .padding(.horizontal)

                    // MARK: - Edit Profile
                    Button {
                        path.append(AppRoute.editprofile)
                    } label: {
                        Text("Edit Profile")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.gray.opacity(0.4))
                            )
                    }
                    .padding(.horizontal)

                    // MARK: - Logout
                    Button {
                        // logout logic
                    } label: {
                        Text("Log out")
                            .foregroundColor(.red)
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(14)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(Color.red.opacity(0.4))
                            )
                    }
                    .padding(.horizontal)
                }
                .padding(.top)
            }

            // MARK: - Bottom Navigation
            Divider()

            HStack {
                Spacer()

                Button {
                    path.append(AppRoute.homeview)
                } label: {
                    Image(systemName: "house")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.gray)
                }

                Spacer()
            }
            .padding(.vertical, 12)
            .background(Color.white)
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Helpers
    private func statView(value: String, title: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline)
                .fontWeight(.semibold)

            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private func menuRow(
        icon: String,
        title: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .foregroundColor(.green)
                    .frame(width: 36, height: 36)
                    .background(Color.green.opacity(0.15))
                    .clipShape(Circle())

                Text(title)
                    .foregroundColor(.primary)

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }
            .padding()
        }
    }

    private func divider() -> some View {
        Divider()
            .padding(.leading, 68)
    }
}
