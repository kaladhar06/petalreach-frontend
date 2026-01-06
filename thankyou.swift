//
//  thankyou.swift
//  PetalReach
//
//  Created by SAIL on 19/12/25.
//
import SwiftUI

struct ThankYouView: View {

    var body: some View {
        ZStack {
            Color(red: 0.98, green: 0.97, blue: 0.94)
                .ignoresSafeArea()

            VStack(spacing: 32) {

                Spacer()

                // MARK: - Top Illustration
                Image(systemName: "leaf.arrow.triangle.circlepath")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 120, height: 120)
                    .foregroundColor(Color(red: 0.45, green: 0.5, blue: 0.4))
                    .opacity(0.6)

                // MARK: - Title & Quote
                VStack(spacing: 16) {
                    Text("Thank You")
                        .font(.largeTitle)
                        .fontWeight(.medium)
                        .foregroundColor(Color(red: 0.2, green: 0.25, blue: 0.2))

                    Text("""
"Nature does not hurry,
yet everything is accomplished."
""")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }

                Spacer()

                // MARK: - Bottom Illustration
                Image(systemName: "leaf")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(Color(red: 0.45, green: 0.5, blue: 0.4))
                    .opacity(0.5)

                Spacer()

                // MARK: - Login Button
                Button(action: {
                    // Navigate to Login
                }) {
                    Text("Login")
                        .font(.title3)
                        .fontWeight(.medium)
                        .foregroundColor(.black)
                        .frame(width: 200, height: 50)
                        .background(Color(red: 0.45, green: 0.5, blue: 0.4))
                        .cornerRadius(4)
                }

                Spacer()
            }
        }
    }
}

// MARK: - Preview
#Preview {
    ThankYouView()
}

