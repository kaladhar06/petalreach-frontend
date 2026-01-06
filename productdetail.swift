import SwiftUI
import UIKit

// MARK: - Product Detail View
struct ProductDetailView: View {
    @State private var quantity = 1              // Quantity in KG
    @State private var showCartAlert = false
    @Binding var path: NavigationPath
    
    let flower: FlowerList

    private var pricePerKg: Int {
        // Handle decimal strings like "150.00" by parsing as Double first
        Int(Double(flower.pricePerKg) ?? 0)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                ImageCarouselView(imageName: flower.imagePath)
                titleSection
                SellerCardView(path: $path, sellerName: "", phone: flower.contactPhone)
                buyOptions
                DeliveryInfoView()
                actionButtons
                FeaturesView()
                LocationView(location: "\(flower.village), \(flower.district), \(flower.state)")
                ReviewsSectionView()
            }
            .padding()
        }
        .onAppear {
            // Track this flower as recently viewed
            FlowerDataManager.shared.addToRecentlyViewed(flower)
        }
        .navigationDestination(for: AppRoute.self) { route in
            if route == .address {
                Text("Checkout Screen")
                    .font(.largeTitle)
            }
        }
    }

    // MARK: - Subviews
    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(flower.flowerName)
                .font(.title2)
                .fontWeight(.semibold)

//            HStack {
//                RatingView(rating: Double(flower.rating) ?? 4.5)
//                Text("\(flower.rating) (\(flower.reviews) reviews)")
//                    .font(.caption)
//                    .foregroundColor(.gray)
//            }
        }
    }

    // MARK: - KG ONLY BUY OPTIONS
    private var buyOptions: some View {
        VStack(spacing: 12) {

            Text("Quantity (KG)")
                .font(.subheadline)
                .fontWeight(.semibold)

            QuantitySelector(quantity: $quantity)

            PriceCardView(price: quantity * pricePerKg)
        }
    }

    private var actionButtons: some View {
        HStack {
            OutlineButton(title: "Add to Cart") {
                // Actually add to cart
                FlowerDataManager.shared.addToCart(flower, quantity: quantity)
                showCartAlert = true
            }

            FilledButton(title: "Order Now") {
                // Add to cart and go to checkout
                FlowerDataManager.shared.addToCart(flower, quantity: quantity)
                path.append(AppRoute.address)
            }
        }
        .alert("Added to Cart", isPresented: $showCartAlert) {
            Button("View Cart") {
                path.append(AppRoute.cartview)
            }
            Button("Continue Shopping", role: .cancel) {}
        } message: {
            Text("\(quantity) kg of \(flower.flowerName) added to your cart")
        }
    }
}

// MARK: - Image Carousel
struct ImageCarouselView: View {
    let imageName: String
    
    var body: some View {
        AsyncImage(
            url: URL(string: ServiceApi.baseURL + imageName)
        ) { phase in
            switch phase {
            case .empty:
                ProgressView()
                    .frame(height: 130)

            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()
                    .frame(height: 160)
                    .cornerRadius(14)
                    .clipped()

            case .failure:
                Image(systemName: "photo")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 60)
                    .foregroundColor(.gray)
                    .frame(height: 160)

            @unknown default:
                EmptyView()
            }
        }
    }
}

// MARK: - Rating
struct RatingView: View {
    let rating: Double

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<5, id: \.self) {
                Image(systemName: $0 < Int(rating) ? "star.fill" : "star")
                    .foregroundColor(.yellow)
            }
        }
    }
}

// MARK: - Seller Card
struct SellerCardView: View {
    @Binding var path: NavigationPath
    let sellerName: String
    let phone: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "person.circle.fill")
                .font(.largeTitle)
                .foregroundColor(.gray)

            VStack(alignment: .leading, spacing: 4) {
                Text(sellerName)
                    .font(.headline)
                    .foregroundColor(.green)
                HStack(spacing: 4) {
                    RatingView(rating: 4.8)
                    Text("4.8")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                Text(phone)
                    .font(.subheadline)
                    .foregroundColor(.primary)
            }

            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(14)
    }
}

// MARK: - Quantity (KG)
struct QuantitySelector: View {
    @Binding var quantity: Int

    var body: some View {
        HStack {
            Button {
                if quantity > 1 { quantity -= 1 }
            } label: {
                Text("-")
                    .font(.headline)
            }

            Text("\(quantity) kg")
                .frame(minWidth: 60)

            Button {
                quantity += 1
            } label: {
                Text("+")
                    .font(.headline)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Price
struct PriceCardView: View {
    let price: Int

    var body: some View {
        Text("₹\(price)")
            .font(.title2)
            .fontWeight(.bold)
            .foregroundColor(.green)
    }
}

// MARK: - Delivery
struct DeliveryInfoView: View {
    var body: some View {
        HStack {
            Image(systemName: "truck")
            Text("Delivery in 2 days")
            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Buttons
struct FilledButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(title, action: action)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.green)
            .foregroundColor(.white)
            .cornerRadius(12)
    }
}

struct OutlineButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(title, action: action)
            .frame(maxWidth: .infinity)
            .padding()
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.green)
            )
    }
}

// MARK: - Features
struct FeaturesView: View {
    let features = ["Large blooms", "Bright yellow", "Event decoration"]

    var body: some View {
        VStack(alignment: .leading) {
            Text("Features").bold()
            ForEach(features, id: \.self) {
                Text("• \($0)")
            }
        }
    }
}

// MARK: - Location
struct LocationView: View {
    let location: String
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Location").bold()
            Text(location)
                .foregroundColor(.gray)
        }
    }
}

// MARK: - Reviews
struct ReviewsSectionView: View {
    var body: some View {
        VStack(alignment: .leading) {
            Text("Reviews").bold()
            Text("⭐️⭐️⭐️⭐️⭐️ Great quality!")
        }
    }
}

// MARK: - Preview
