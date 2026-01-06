//
//  helpcenter.swift
//  PetalReach
//
//  Created by SAIL on 19/12/25.
//
import SwiftUI

struct HelpCenterView: View {
    @Binding var path: NavigationPath
    @State private var searchText = ""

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
                    Text("Help Center")
                        .font(.title)
                        .fontWeight(.bold)

                    Text("Find guides, support, and answers to your questions.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)

                    Capsule()
                        .fill(Color.pink.opacity(0.6))
                        .frame(width: 50, height: 4)
                        .padding(.top, 8)
                }

                // MARK: - For Growers
                helpSection(
                    icon: "leaf",
                    iconColor: .green,
                    title: "For Growers",
                    description: "Guides on how to list your flowers, manage inventory, and handle incoming orders efficiently.",
                    bullets: ["Listing Best Practices", "Managing Availability"]
                )

                // MARK: - For Decorators
                helpSection(
                    icon: "magnifyingglass",
                    iconColor: .pink,
                    title: "For Decorators",
                    description: "Learn how to search effectively, filter by flower types, and place bulk orders for your events.",
                    bullets: ["Advanced Filtering", "Bulk Order Process"]
                )

                // MARK: - Orders & Tracking
                helpSection(
                    icon: "shippingbox",
                    iconColor: .blue,
                    title: "Orders & Tracking",
                    description: "Support for tracking your shipments, communicating with counterparties, and resolving delivery issues.",
                    bullets: []
                )
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Inline Help Section Builder
    private func helpSection(
        icon: String,
        iconColor: Color,
        title: String,
        description: String,
        bullets: [String]
    ) -> some View {

        VStack(alignment: .leading, spacing: 12) {
            HStack {
                HStack(spacing: 12) {
                    Image(systemName: icon)
                        .foregroundColor(iconColor)
                        .padding(10)
                        .background(iconColor.opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 8))

                    Text(title)
                        .font(.headline)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.gray)
            }

            Text(description)
                .font(.subheadline)
                .foregroundColor(.secondary)

            ForEach(bullets, id: \.self) { item in
                HStack(spacing: 8) {
                    Image(systemName: "doc.text")
                        .font(.footnote)
                        .foregroundColor(.gray)

                    Text(item)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
    }
}



