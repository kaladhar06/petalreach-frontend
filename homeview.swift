import SwiftUI

// MARK: - MAIN VIEW
struct HomeView: View {
    @Binding var path: NavigationPath
    @StateObject private var viewModel = HomeViewModel()
   
    @State private var searchText = ""
    @State private var selectedCategory: String = "" // Track selected category
    @FocusState private var isSearchFocused: Bool // Focus state for search field

    // Computed property to filter flowers based on search and category
    private var filteredFlowers: [FlowerList] {
        var result = viewModel.activeListings
        
        // Filter by search text
        if !searchText.isEmpty {
            result = result.filter { flower in
                flower.flowerName.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Filter by selected category (if not searching)
        if searchText.isEmpty && !selectedCategory.isEmpty {
            result = result.filter { flower in
                flower.flowerName.localizedCaseInsensitiveContains(selectedCategory)
            }
        }
        
        return result
    }

    var body: some View {
        VStack(spacing: 0) {
            headerView

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    categorySection
                    featuredHeader
                    
                    if viewModel.isLoading {
                        ProgressView("Loading flowers...")
                            .frame(maxWidth: .infinity)
                            .padding()
                    } else {
                        productGrid
                    }
                }
                .padding()
            }

            bottomTabBar
        }
        .background(Color(.systemGroupedBackground))
        .onAppear {
            // Always fetch fresh data when view appears
            print("🏠 HomeView appeared - fetching flowers")
            viewModel.fetchFlowers(search: "") { success, message in
                if success {
                    print("✅ HomeView loaded: \(viewModel.flowers.count) flowers")
                } else {
                    print("❌ HomeView Error: \(message)")
                }
            }
        }
        .onReceive(FlowerDataManager.shared.$shouldRefreshHome) { shouldRefresh in
            if shouldRefresh {
                print("🔄 Refresh triggered for HomeView")
                viewModel.fetchFlowers(search: "") { _, _ in }
                FlowerDataManager.shared.shouldRefreshHome = false
            }
        }
        .alert("Error", isPresented: $viewModel.showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "Something went wrong")
        }
        .onAppear {
            
            viewModel.fetchFlowers { success, message in
                if success {
                   
                } else {
                    print("❌ Error: \(message ?? "")")
                }
            }
        }
    }
    
    // Filter sample products based on selected category
    
}

// MARK: - HEADER
extension HomeView {

    var headerView: some View {
        HStack(spacing: 12) {

            Button(action: {}) {
                Image(systemName: "leaf.circle.fill")
                    .font(.title2)
                    .foregroundColor(.green)
            }

            // Functional Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)

                TextField("Search flowers...", text: $searchText)
                    .focused($isSearchFocused)
                    .textInputAutocapitalization(.never)
                    .onChange(of: searchText) { newValue in
                        // Clear category when user starts searching
                        if !newValue.isEmpty {
                            selectedCategory = ""
                        }
                    }

                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(10)
            .background(Color(.systemGray6))
            .cornerRadius(14)

            Button {
                path.append(AppRoute.recentlyview)
            } label: {
                Image(systemName: "eye")
            }

            Button {
                path.append(AppRoute.cartview)
            } label: {
                ZStack {
                    Image(systemName: "cart")

                    Text("2")
                        .font(.caption2)
                        .foregroundColor(.white)
                        .frame(width: 16, height: 16)
                        .background(Color.green)
                        .clipShape(Circle())
                        .offset(x: 8, y: -8)
                }
            }
        }
        .padding()
        .background(Color.white)
    }
}

// MARK: - CATEGORY SECTION
extension HomeView {

    var categorySection: some View {
        VStack(alignment: .leading, spacing: 12) {

            Text("Browse Categories")
                .font(.headline)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    categoryButton("🌹", "Rose")
                    categoryButton("🌷", "Lily")
                    categoryButton("🌼", "Jasmine")
                    categoryButton("🌻", "Sunflower")
                    categoryButton("🌼", "Marigold")
                    categoryButton("🌺", "Carnation")
                }
                .padding(.horizontal)
            }
        }
    }

    func categoryButton(_ icon: String, _ title: String) -> some View {
        let isSelected = selectedCategory == title
        
        return Button(action: {
            // Clear search when selecting category
            searchText = ""
            // Toggle category - tap again to deselect
            if selectedCategory == title {
                selectedCategory = ""
            } else {
                selectedCategory = title
            }
        }) {
            VStack(spacing: 8) {
                Text(icon)
                    .font(.title2)
                    .frame(width: 64, height: 64)
                    .background(isSelected ? Color.green.opacity(0.2) : Color.white)
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.05), radius: 4)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(isSelected ? Color.green : Color.clear, lineWidth: 2)
                    )

                Text(title)
                    .font(.caption)
                    .foregroundColor(isSelected ? .green : .black)
                    .fontWeight(isSelected ? .semibold : .regular)
            }
        }
    }
}

// MARK: - FEATURED HEADER
extension HomeView {

    var featuredHeader: some View {
        HStack {
            Text(selectedCategory.isEmpty ? "Featured Flowers Nearby" : "\(selectedCategory) Flowers")
                .font(.headline)

            Spacer()

            Button("View All") {
                selectedCategory = "" // Clear category filter
                viewModel.fetchFlowers(search: "") { _, _ in }
            }
            .foregroundColor(.green)
            .font(.subheadline)
        }
    }
}

// MARK: - PRODUCT GRID (API Data)
extension HomeView {
    
    var productGrid: some View {
        let columns = [
            GridItem(.flexible(), spacing: 16),
            GridItem(.flexible(), spacing: 16)
        ]
        
        return LazyVGrid(columns: columns, spacing: 16) {
            
            if filteredFlowers.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .font(.largeTitle)
                        .foregroundColor(.gray.opacity(0.5))
                    Text("No \(selectedCategory.isEmpty ? searchText : selectedCategory) flowers found")
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
            } else {
                ForEach(filteredFlowers, id: \.id) { product in
                    Button {
                        path.append(AppRoute.productdetail(product))
                    } label: {
                        productCard(product)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        
    }
    
    // MARK: - PRODUCT GRID (Sample Data - fallback with filtering)
}

// MARK: - FLOWER CARD (API Data)
extension HomeView {

    func flowerCard(_ flower: HomeFlower) -> some View {
        VStack(alignment: .leading, spacing: 10) {

            ZStack(alignment: .topLeading) {
                AsyncImage(url: URL(string: flower.displayImage)) { img in
                    img.resizable()
                        .scaledToFill()
                } placeholder: {
                    Color.gray.opacity(0.2)
                }
                .frame(height: 130)
                .cornerRadius(14)
                .clipped()

                Text(flower.stockStatus)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(flower.stockStatus == "In Stock" ? Color.green.opacity(0.9) : Color.red.opacity(0.9))
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .padding(8)
            }

            Text(flower.flower_name)
                .font(.headline)

            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                Text(flower.rating ?? "4.5")
                Text("(\(flower.total_reviews ?? 0))")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            HStack(spacing: 4) {
                Text("₹\(flower.displayPrice)")
                    .foregroundColor(.green)
                    .font(.headline)
                Text("/kg")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            HStack(spacing: 6) {
                Image(systemName: "person.circle.fill")
                Text(flower.seller_name ?? "Grower")
            }
            .font(.caption)
            .foregroundColor(.gray)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(18)
        .shadow(color: .black.opacity(0.06), radius: 6)
    }
}

// MARK: - PRODUCT CARD (Sample Data)
extension HomeView {

    func productCard(_ product: FlowerList) -> some View {
        VStack(alignment: .leading, spacing: 10) {

            ZStack(alignment: .topLeading) {

                AsyncImage(
                    url: URL(string: ServiceApi.baseURL + product.imagePath)
                ) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(height: 130)

                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(height: 130)
                            .cornerRadius(14)
                            .clipped()

                    case .failure:
                        Image(systemName: "photo")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 60)
                            .foregroundColor(.gray)
                            .frame(height: 130)

                    @unknown default:
                        EmptyView()
                    }
                }

                // Stock badge
                Text("In Stock")
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.green.opacity(0.9))
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .padding(8)
            }


            Text(product.flowerName)
                .font(.headline)

//            HStack(spacing: 4) {
//                Image(systemName: "star.fill")
//                    .foregroundColor(.yellow)
//                Text("\(product.rating, specifier: "%.1f")")
//                Text("(\(product.reviews))")
//                    .font(.caption)
//                    .foregroundColor(.gray)
//            }

            HStack(spacing: 4) {
                Text("₹\(product.pricePerKg)")
                    .foregroundColor(.green)
                    .font(.headline)
                Text("\(product.availableQuantityKg)/kg")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            HStack(spacing: 6) {
                Image(systemName: "person.circle.fill")
              
            }
            .font(.caption)
            .foregroundColor(.gray)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(18)
        .shadow(color: .black.opacity(0.06), radius: 6)
    }
}

// MARK: - BOTTOM TAB BAR
extension HomeView {

    var bottomTabBar: some View {
        HStack {
            Spacer()
            Button(action: {}) { Image(systemName: "house") }
            Spacer()
            Button(action: {
                isSearchFocused = true // Focus the search field
            }) { Image(systemName: "magnifyingglass") }
            Spacer()

            Button {
                path.append(AppRoute.orderjourney)
            } label: {
                Image(systemName: "cube.box")
            }

            Spacer()

            Button {
                path.append(AppRoute.profileview)
            } label: {
                Image(systemName: "person")
            }
            Spacer()
        }
        .padding()
        .background(Color.white)
    }
}

// MARK: - DATA MODEL (Sample Data)
struct Product: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let image: String
    let category: String  // Added category field
    let rating: Double
    let reviews: Int
    let price: Int
    let seller: String
}

// MARK: - SAMPLE DATA (Fallback) - Now with categories
let products: [Product] = [
    Product(name: "Sunflower", image: "sunflower", category: "Sunflower", rating: 4.5, reviews: 23, price: 350, seller: "Ramesh Kumar"),
    Product(name: "Premium Red Rose", image: "rose", category: "Rose", rating: 4.8, reviews: 45, price: 450, seller: "Ramesh Kumar"),
    Product(name: "White Rose", image: "white_rose", category: "Rose", rating: 4.7, reviews: 52, price: 400, seller: "Ramesh Kumar"),
    Product(name: "Red Carnation", image: "carnation", category: "Carnation", rating: 4.6, reviews: 41, price: 500, seller: "Priya Sharma"),
    Product(name: "Yellow Marigold", image: "marigold", category: "Marigold", rating: 4.6, reviews: 34, price: 150, seller: "Suresh Reddy"),
    Product(name: "Orange Marigold", image: "orange_marigold", category: "Marigold", rating: 4.4, reviews: 28, price: 180, seller: "Suresh Reddy"),
    Product(name: "White Jasmine", image: "jasmine", category: "Jasmine", rating: 4.9, reviews: 78, price: 800, seller: "Lakshmi Devi"),
    Product(name: "Pink Lily", image: "lily", category: "Lily", rating: 4.7, reviews: 56, price: 600, seller: "Priya Sharma")
]
