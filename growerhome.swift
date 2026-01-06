import SwiftUI

struct SellerDashboardView: View {

    @Binding var path: NavigationPath
    @StateObject private var viewModel = SellerDashboardViewModel()
    
    // Delete confirmation
    @State private var showDeleteAlert = false
    @State private var flowerToDelete: FlowerList?

    // TEMP: hardcode growerId = 1
    private let growerId: Int = 3

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                topBarView
                welcomeTextView
                outOfStockAlertsView
                activeListingsHeaderView
                productCardsView
            }
            .padding(.vertical)
        }
        .background(Color(.systemGroupedBackground))
        .alert("Delete Flower", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {
                flowerToDelete = nil
            }
            Button("Delete", role: .destructive) {
                if let flower = flowerToDelete {
                    viewModel.deleteFlower(id: flower.id) {
                        viewModel.fetchFlowers { _, _ in }
                    }
                    flowerToDelete = nil
                }
            }
        } message: {
            Text("Are you sure you want to delete '\(flowerToDelete?.flowerName ?? "")'? This action cannot be undone.")
        }
        .onAppear {
            // Always fetch fresh data when view appears
            print("🏠 GrowerHome appeared - fetching flowers for grower \(growerId)")
            viewModel.fetchFlowers { success, message in
                if success {
                    print("✅ Flowers loaded: \(viewModel.activeListings.count) active")
                } else {
                    print("❌ Error: \(message ?? "")")
                }
            }
        }
        .onReceive(FlowerDataManager.shared.$shouldRefreshGrowerHome) { shouldRefresh in
            if shouldRefresh {
                print("🔄 Refresh triggered for GrowerHome")
                viewModel.fetchFlowers { _, _ in }
                FlowerDataManager.shared.shouldRefreshGrowerHome = false
            }
        }
    }

    // MARK: - Sub Views

    private var topBarView: some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: "leaf.circle.fill")
                    .foregroundColor(.green)
                    .font(.title2)

                Text("Petal Reach")
                    .font(.headline)
                    .foregroundColor(.green)
            }

            Spacer()

            Button {
                path.append(AppRoute.addflower)
            } label: {
                HStack {
                    Image(systemName: "plus")
                    Text("Add Flower")
                }
                .font(.caption)
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.green)
                .cornerRadius(10)
            }

            Button {
                path.append(AppRoute.profileview)
            } label: {
                Image(systemName: "person.crop.circle")
                    .font(.title3)
                    .foregroundColor(.black)
            }
        }
        .padding(.horizontal)
    }

    private var welcomeTextView: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Welcome back")
                .font(.title3)
                .fontWeight(.semibold)

            Text("Manage your flower listings and track your sales")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal)
    }

    @ViewBuilder
    private var outOfStockAlertsView: some View {
        if !viewModel.outOfStock.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)

                    Text("Out of Stock Alerts")
                        .font(.subheadline)
                        .fontWeight(.medium)
                }

                ForEach(viewModel.outOfStock) { flower in
                    outOfStockRow(flower: flower)
                }
            }
            .padding(.horizontal)
        }
    }

    private func outOfStockRow(flower: Flower) -> some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: flower.flower_image ?? "")) { img in
                img.resizable()
            } placeholder: {
                Color.gray.opacity(0.2)
            }
            .frame(width: 44, height: 44)
            .cornerRadius(8)

            VStack(alignment: .leading, spacing: 4) {
                Text(flower.flower_name)
                    .font(.subheadline)

                Text("Out of Stock")
                    .font(.caption)
                    .foregroundColor(.red)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(8)
            }

            Spacer()

            Button {
                path.append(AppRoute.stock)
            } label: {
                Text("Update Stock")
                    .font(.caption)
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Color.green)
                    .cornerRadius(10)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(radius: 4)
    }

    private var activeListingsHeaderView: some View {
        HStack {
            Text("Your Active Listings")
                .font(.headline)

            Spacer()

            Button("Add New") {
                path.append(AppRoute.addflower)
            }
            .font(.caption)
            .foregroundColor(.green)
        }
        .padding(.horizontal)
    }

    private var productCardsView: some View {
        VStack(spacing: 20) {
            ForEach(viewModel.activeListings) { flowerItem in
                productCard(flower: flowerItem)
            }
        }
        .padding(.horizontal)
    }

    // MARK: PRODUCT CARD
    func productCard(flower: FlowerList) -> some View {
        VStack(alignment: .leading, spacing: 12) {

            ZStack(alignment: .topLeading) {
                AsyncImage(url: URL(string: ServiceApi.baseURL+"\(flower.imagePath)")) { img in
                    img.resizable().scaledToFill()
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(height: 180)
                .clipped()
                .cornerRadius(16)

                Text(flower.status)
                    .font(.caption)
                    .foregroundColor(.green)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.green.opacity(0.15))
                    .cornerRadius(10)
                    .padding(10)
            }

            Text(flower.flowerName)
                .font(.subheadline)
                .fontWeight(.medium)

            Text("₹ \(flower.pricePerKg) /kg")
                .font(.subheadline)
                .foregroundColor(.green)

            HStack(spacing: 12) {
                // Edit Button
                Button {
                    path.append(AppRoute.addflower)
                } label: {
                    HStack {
                        Image(systemName: "pencil")
                        Text("Edit")
                    }
                    .font(.caption)
                    .foregroundColor(.green)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.green)
                    )
                }
                
                // Delete Button
                Button {
                    flowerToDelete = flower
                    showDeleteAlert = true
                } label: {
                    HStack {
                        Image(systemName: "trash")
                        Text("Delete")
                    }
                    .font(.caption)
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.red)
                    )
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20)
        .shadow(radius: 6)
    }
}

