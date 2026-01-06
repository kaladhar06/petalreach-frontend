import SwiftUI

struct CartView: View {
    @Binding var path: NavigationPath
    @ObservedObject private var cartManager = FlowerDataManager.shared

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 16) {

                // MARK: - Header
                HStack {
                    Button {
                        path.removeLast()
                    } label: {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.black)
                    }

                    Text("Your Cart (\(cartManager.cartCount))")
                        .font(.system(size: 18, weight: .semibold))

                    Spacer()

                    if !cartManager.cartItems.isEmpty {
                        Button(role: .destructive) {
                            cartManager.clearCart()
                        } label: {
                            Text("Clear All")
                                .font(.system(size: 14))
                        }
                    }
                }
                .padding()

                if cartManager.cartItems.isEmpty {
                    // Empty cart state
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "cart")
                            .font(.system(size: 60))
                            .foregroundColor(.gray.opacity(0.5))
                        
                        Text("Your cart is empty")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        Text("Add some flowers to get started!")
                            .font(.subheadline)
                            .foregroundColor(.gray.opacity(0.7))
                        
                        Button {
                            path.removeLast()
                        } label: {
                            Text("Continue Shopping")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 12)
                                .background(Color.green)
                                .cornerRadius(10)
                        }
                    }
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 16) {

                            // MARK: - Cart Items
                            ForEach(cartManager.cartItems) { item in
                                cartItemCard(item: item)
                            }

                            // MARK: - Estimated Delivery
                            estimatedDeliveryCard

                            // MARK: - Order Summary
                            orderSummaryCard
                        }
                        .padding(.horizontal)
                    }

                    Spacer()

                    // MARK: - Checkout Button
                    Button {
                        path.append(AppRoute.address)
                    } label: {
                        Text("Proceed to Checkout")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .cornerRadius(12)
                    }
                    .padding()
                }
            }
        }
    }

    // MARK: - Cart Item Card
    func cartItemCard(item: CartItem) -> some View {
        VStack(spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                AsyncImage(url: URL(string: ServiceApi.baseURL + item.flower.imagePath)) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(width: 70, height: 70)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(width: 70, height: 70)
                            .cornerRadius(10)
                            .clipped()
                    case .failure:
                        Image(systemName: "photo")
                            .frame(width: 70, height: 70)
                            .foregroundColor(.gray)
                    @unknown default:
                        EmptyView()
                    }
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(item.flower.flowerName)
                        .font(.system(size: 16, weight: .semibold))

                    Text("₹\(item.flower.pricePerKg)/kg")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)

                    HStack(spacing: 12) {
                        quantityButton("-") {
                            cartManager.updateQuantity(for: item.flower.id, quantity: item.quantity - 1)
                        }

                        Text("\(item.quantity) kg")
                            .font(.system(size: 14, weight: .medium))

                        quantityButton("+") {
                            cartManager.updateQuantity(for: item.flower.id, quantity: item.quantity + 1)
                        }
                    }
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 10) {
                    Button {
                        cartManager.removeFromCart(item.flower.id)
                    } label: {
                        Image(systemName: "trash")
                            .foregroundColor(.red.opacity(0.7))
                    }

                    Text("₹\(Int(item.subtotal))")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.green)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }

    // MARK: - Estimated Delivery Card
    var estimatedDeliveryCard: some View {
        HStack(spacing: 12) {
            Image(systemName: "truck")
                .foregroundColor(.green)
                .frame(width: 40, height: 40)
                .background(Color.green.opacity(0.15))
                .cornerRadius(10)

            VStack(alignment: .leading, spacing: 4) {
                Text("Estimated Delivery")
                    .font(.system(size: 15, weight: .semibold))

                Text("2-3 days based on your location")
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
            }

            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }

    // MARK: - Order Summary Card
    var orderSummaryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Order Summary")
                .font(.system(size: 16, weight: .semibold))

            summaryRow(title: "Subtotal", value: "₹\(Int(cartManager.cartSubtotal))")
            summaryRow(title: "Delivery Fee", value: "₹\(Int(cartManager.deliveryFee))")

            Divider()

            summaryRow(title: "Total", value: "₹\(Int(cartManager.cartTotal))", isTotal: true)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }

    // MARK: - Helpers
    func summaryRow(title: String, value: String, isTotal: Bool = false) -> some View {
        HStack {
            Text(title)
                .font(.system(size: isTotal ? 16 : 14, weight: isTotal ? .semibold : .regular))

            Spacer()

            Text(value)
                .font(.system(size: isTotal ? 16 : 14, weight: isTotal ? .semibold : .regular))
                .foregroundColor(isTotal ? .green : .black)
        }
    }

    func quantityButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(title == "+" ? .white : .black)
                .frame(width: 30, height: 30)
                .background(title == "+" ? Color.green : Color.gray.opacity(0.2))
                .cornerRadius(8)
        }
    }
}
