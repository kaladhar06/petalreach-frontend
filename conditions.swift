//
//  conditions.swift
//  PetalReach
//
//  Created by SAIL on 19/12/25.
//
import SwiftUI

struct TermsOfServiceView: View {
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
                    }

                    Spacer()

                    Image(systemName: "line.3.horizontal")
                        .font(.title3)
                }
                .padding(.bottom, 8)

                // MARK: - Title
                VStack(spacing: 8) {
                    Text("Terms of Service")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Please read these terms carefully before using our platform.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Capsule()
                        .fill(Color.red.opacity(0.6))
                        .frame(width: 40, height: 4)
                        .padding(.top, 8)
                }

                // MARK: - Agreement Overview
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        Image(systemName: "scale.3d")
                            .foregroundColor(.green)
                            .padding(8)
                            .background(Color.green.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 8))

                        Text("Agreement Overview")
                            .font(.headline)
                    }

                    Text("Welcome to PetalReach (v1.0.0). By accessing or using our platform, you agree to be bound by these terms. PetalReach connects flower growers and decorators for easy flower sourcing, creating a seamless marketplace for the floral industry.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)

                // MARK: - User Responsibilities
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        Image(systemName: "person.2.fill")
                            .foregroundColor(.pink)
                            .padding(8)
                            .background(Color.pink.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 8))

                        Text("User Responsibilities")
                            .font(.headline)
                    }

                    Text("Users must provide accurate, up-to-date information while listing products or placing orders. Integrity is the foundation of our community.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)

                // MARK: - Grower Obligations
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        Image(systemName: "shield.checkerboard")
                            .foregroundColor(.green)
                            .padding(8)
                            .background(Color.green.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 8))

                        Text("Grower Obligations")
                            .font(.headline)
                    }

                    Text("Growers are responsible for ensuring flower quality matches their listings and maintaining accurate availability status.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)

                // MARK: - Decorator Commitments
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        Image(systemName: "pencil.and.outline")
                            .foregroundColor(.blue)
                            .padding(8)
                            .background(Color.blue.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 8))

                        Text("Decorator Commitments")
                            .font(.headline)
                    }

                    Text("Decorators are responsible for confirming orders promptly and ensuring payments are processed on time according to platform guidelines.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)

                // MARK: - Platform Liability
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 12) {
                        Image(systemName: "exclamationmark.circle")
                            .foregroundColor(.orange)
                            .padding(8)
                            .background(Color.orange.opacity(0.15))
                            .clipShape(RoundedRectangle(cornerRadius: 8))

                        Text("Platform Liability")
                            .font(.headline)
                    }

                    Text("PetalReach acts as a facilitator. We are not responsible for disputes arising directly between growers and decorators regarding specific orders.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16)
                .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }
}


