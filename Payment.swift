import SwiftUI

// MARK: - Payment Method Enum
enum PaymentMethod: String, CaseIterable {
    case upi = "UPI"
    case card = "Card"
    case cod = "Cash on Delivery"
}

struct CheckoutPaymentView: View {

    @Binding var path: NavigationPath
    @State private var selectedMethod: PaymentMethod = .upi
    @State private var isPlacingOrder = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    @ObservedObject private var cartManager = FlowerDataManager.shared
    @StateObject private var orderViewModel = OrderJourneyViewModel()
    
    @AppStorage("userId") private var userId: Int = 1

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 20) {

                // MARK: - Header
                headerView

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {

                        paymentMethodCard
                        orderSummaryCard
                    }
                    .padding(.horizontal)
                }

                Spacer()

                placeOrderButton
            }
            
            if isPlacingOrder {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                ProgressView("Placing order...")
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
            }
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
    }
}

// MARK: - Header
private extension CheckoutPaymentView {
    var headerView: some View {
        HStack {
            Button {
                path.removeLast()
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundColor(.black)
            }

            Text("Checkout")
                .font(.system(size: 18, weight: .semibold))

            Spacer()
        }
        .padding()
    }
}

// MARK: - Payment Method Section
private extension CheckoutPaymentView {
    var paymentMethodCard: some View {
        VStack(alignment: .leading, spacing: 16) {

            Text("Payment Method")
                .font(.system(size: 16, weight: .semibold))

            paymentOption(
                title: "UPI",
                subtitle: "Pay using any UPI app",
                icon: "wallet.pass",
                method: .upi
            )

            paymentOption(
                title: "Card",
                subtitle: "Credit or Debit card",
                icon: "creditcard",
                method: .card
            )

            paymentOption(
                title: "Cash on Delivery",
                subtitle: "Pay when you receive",
                icon: "banknote",
                method: .cod
            )
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Payment Option Button
private extension CheckoutPaymentView {
    func paymentOption(
        title: String,
        subtitle: String,
        icon: String,
        method: PaymentMethod
    ) -> some View {

        let isSelected = selectedMethod == method

        return Button {
            selectedMethod = method
        } label: {
            HStack(spacing: 12) {

                Image(systemName: icon)
                    .foregroundColor(isSelected ? .green : .gray)
                    .frame(width: 36, height: 36)
                    .background(
                        Color.green.opacity(isSelected ? 0.15 : 0.1)
                    )
                    .cornerRadius(8)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.black)

                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                }

                Spacer()

                // Radio Button
                Circle()
                    .stroke(isSelected ? Color.green : Color.gray.opacity(0.4), lineWidth: 2)
                    .frame(width: 20, height: 20)
                    .overlay(
                        Circle()
                            .fill(isSelected ? Color.green : .clear)
                            .frame(width: 10, height: 10)
                    )
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.green : Color.gray.opacity(0.3), lineWidth: 1.5)
                    .background(
                        isSelected ? Color.green.opacity(0.05) : Color.clear
                    )
            )
        }
    }
}

// MARK: - Order Summary
private extension CheckoutPaymentView {
    var orderSummaryCard: some View {
        VStack(alignment: .leading, spacing: 14) {

            Text("Order Summary")
                .font(.system(size: 16, weight: .semibold))

            // Show actual cart items
            ForEach(cartManager.cartItems) { item in
                HStack {
                    Text("\(item.flower.flowerName) × \(item.quantity) kg")
                    Spacer()
                    Text("₹\(Int(item.subtotal))")
                }
                .font(.system(size: 14))
                .foregroundColor(.gray)
            }

            Divider()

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
}

// MARK: - Place Order Button
private extension CheckoutPaymentView {
    var placeOrderButton: some View {
        Button {
            placeOrder()
        } label: {
            Text("Place Order")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(cartManager.cartItems.isEmpty ? Color.gray : Color.green)
                .cornerRadius(12)
        }
        .disabled(cartManager.cartItems.isEmpty || isPlacingOrder)
        .padding()
    }
    
    func placeOrder() {
        guard !cartManager.cartItems.isEmpty else { return }
        
        isPlacingOrder = true
        
        // Get address from UserDefaults or use default
        let userName = UserDefaults.standard.string(forKey: "userName") ?? "Customer"
        let userPhone = UserDefaults.standard.string(forKey: "userPhone") ?? ""
        let defaultAddress = "\(userName), \(userPhone)"
        
        // Place order for first item (or loop for multiple)
        let item = cartManager.cartItems[0]
        
        orderViewModel.placeOrder(
            userId: userId,
            productName: item.flower.flowerName,
            productImage: ServiceApi.baseURL + item.flower.imagePath,
            price: cartManager.cartTotal,
            address: defaultAddress,
            quantity: item.quantity
        ) { success, message in
            isPlacingOrder = false
            
            if success {
                // Clear cart after successful order
                cartManager.clearCart()
                // Navigate to order placed screen
                path.append(AppRoute.orderplaced)
            } else {
                errorMessage = message
                showError = true
            }
        }
    }
}
