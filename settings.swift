import SwiftUI

struct SettingsView: View {

    @Binding var path: NavigationPath

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // MARK: - Header
                VStack(alignment: .leading, spacing: 8) {
                    Button {
                        path.removeLast() // 🔙 Back
                    } label: {
                        Image(systemName: "arrow.left")
                            .font(.title3)
                            .foregroundColor(.black)
                    }

                    Text("Settings")
                        .font(.title2)
                        .fontWeight(.semibold)

                    Text("Manage your account preferences")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .padding(.horizontal)

                // MARK: - Profile & Orders
                cardView {
                    VStack(spacing: 16) {

                        Button {
                            path.append(AppRoute.editprofile)
                        } label: {
                            settingsRow(
                                icon: "person.fill",
                                iconColor: .blue,
                                title: "Edit Profile"
                            )
                        }

                        Divider()

                        Button {
                            path.append(AppRoute.addresslist)
                        } label: {
                            settingsRow(
                                icon: "mappin.circle.fill",
                                iconColor: .orange,
                                title: "Address"
                            )
                        }

                        Divider()

                        Button {
                            path.append(AppRoute.orderjourney)
                        } label: {
                            settingsRow(
                                icon: "cube.box.fill",
                                iconColor: .green,
                                title: "Orders"
                            )
                        }
                    }
                }

                // MARK: - About
                cardView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("About")
                            .font(.headline)

                        Text("Version 1.0.0")
                            .font(.subheadline)
                            .foregroundColor(.gray)

                        Button {
                            path.append(AppRoute.conditions)
                        } label: {
                            aboutLink("Terms of Service")
                        }

                        Button {
                            path.append(AppRoute.privacy)
                        } label: {
                            aboutLink("Privacy Policy")
                        }

                        Button {
                            path.append(AppRoute.help)
                        } label: {
                            aboutLink("Help Center")
                        }
                    }
                }
            }
            .padding(.vertical)
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Components

    private func cardView<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {
        content()
            .padding()
            .background(Color.white)
            .cornerRadius(18)
            .shadow(color: .black.opacity(0.05), radius: 8)
            .padding(.horizontal)
    }

    private func settingsRow(
        icon: String,
        iconColor: Color,
        title: String
    ) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(iconColor)
                .frame(width: 36, height: 36)
                .background(iconColor.opacity(0.15))
                .cornerRadius(10)

            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .contentShape(Rectangle()) // 👈 full row tappable
    }

    private func aboutLink(_ title: String) -> some View {
        Text(title)
            .font(.subheadline)
            .foregroundColor(.blue)
    }
}
