import SwiftUI

struct PrivacyPolicyView: View {
    @Binding var path: NavigationPath
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {

                // MARK: - Header
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: "leaf.fill")
                            .foregroundColor(.green)

                        Text("PetalReach")
                            .fontWeight(.semibold)
                            .foregroundColor(.green)
                    }

                    Spacer()

                    Image(systemName: "line.3.horizontal")
                        .font(.title3)
                        .foregroundColor(.gray)
                }
                .padding(.bottom, 8)

                // MARK: - Title
                VStack(spacing: 10) {
                    Text("Privacy Policy")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("We are committed to protecting your personal data and privacy.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)

                    Capsule()
                        .fill(Color.pink.opacity(0.6))
                        .frame(width: 50, height: 4)
                        .padding(.top, 8)
                }

                // MARK: - Intro Card
                VStack(alignment: .leading, spacing: 12) {
                    Text("""
At PetalReach, we respect user privacy and data security. This policy outlines how we collect, use, and protect your information when you use our floral marketplace services.
""")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)

                // MARK: - Data Usage
                policySection(
                    icon: "eye",
                    iconColor: .green,
                    title: "Data Usage",
                    text: "Personal information collected is used strictly to manage your account, process orders, and improve your experience on the platform. We do not use your data for unrelated marketing purposes."
                )

                // MARK: - Third Party Sharing
                policySection(
                    icon: "share.nodes",
                    iconColor: .pink,
                    title: "Third-Party Sharing",
                    text: "Your user data is never sold to advertisers. We do not share your personal information with third parties without your explicit permission, except as required by law or to facilitate your orders."
                )

                // MARK: - Location Data
                policySection(
                    icon: "location.fill",
                    iconColor: .blue,
                    title: "Location Data",
                    text: "Location and contact details are collected and used solely for order coordination, delivery logistics, and connecting local growers with decorators."
                )

                // MARK: - Security Measures
                policySection(
                    icon: "lock.fill",
                    iconColor: .yellow,
                    title: "Security Measures",
                    text: "We employ industry-standard secure systems and encryption protocols to protect all user information from unauthorized access, alteration, or destruction."
                )
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Inline Policy Section Builder
    private func policySection(icon: String, iconColor: Color, title: String, text: String) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .foregroundColor(iconColor)
                    .padding(10)
                    .background(iconColor.opacity(0.15))
                    .clipShape(Circle())

                Text(title)
                    .font(.headline)
            }

            Text(text)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
    }
}
