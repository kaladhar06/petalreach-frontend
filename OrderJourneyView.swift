//
//  OrderJourneyView.swift
//  PetalReach
//
//  Created by SAIL on 18/12/25.
//
import SwiftUI

// MARK: - Order Status Enum
enum OrderStatusType {
    case processing, shipped, delivered, cancelled
    
    var title: String {
        switch self {
        case .processing: return "Processing"
        case .shipped: return "Shipped"
        case .delivered: return "Delivered"
        case .cancelled: return "Cancelled"
        }
    }
    
    var color: Color {
        switch self {
        case .processing: return .blue
        case .shipped: return .orange
        case .delivered: return .green
        case .cancelled: return .gray
        }
    }
    
    var icon: String {
        switch self {
        case .processing: return "clock"
        case .shipped: return "shippingbox"
        case .delivered: return "checkmark.circle"
        case .cancelled: return "xmark.circle"
        }
    }
}

// MARK: - Main View
struct OrderJourneyView: View {
    @Binding var path: NavigationPath
    @StateObject private var viewModel = OrderJourneyViewModel()
    
    // Use actual logged-in user ID from AppStorage
    @AppStorage("userId") private var userId: Int = 1
    
    var body: some View {
        ZStack {
            Color(red: 0.94, green: 0.97, blue: 0.95)
                .ignoresSafeArea()
            
            if viewModel.isLoading {
                ProgressView("Loading orders...")
                    .progressViewStyle(CircularProgressViewStyle(tint: .green))
            } else if viewModel.orders.isEmpty {
                // Show empty state (no error, just empty)
                VStack(spacing: 16) {
                    Image(systemName: "bag")
                        .font(.system(size: 60))
                        .foregroundColor(.gray.opacity(0.5))
                    
                    Text("No orders yet")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.gray)
                    
                    Text("Your order history will appear here")
                        .font(.system(size: 14))
                        .foregroundColor(.gray.opacity(0.8))
                    
                    Button("Continue Shopping") {
                        path.removeLast()
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .padding(.top, 10)
                }
            } else {
                ScrollView {
                    VStack(spacing: 20) {
                        header
                        orderHistoryCard
                        ordersListSection
                    }
                    .padding()
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    path.removeLast()
                } label: {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.black)
                }
            }
        }
        .onAppear {
            // Fetch orders from API
            viewModel.fetchOrders(userId: userId)
        }
    }
    
    // MARK: - Header
    var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your Journey")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color(red: 0.2, green: 0.35, blue: 0.25))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Order History Card
    var orderHistoryCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Circle()
                    .fill(Color.green)
                    .frame(width: 32, height: 32)
                    .overlay(
                        Image(systemName: "bag.fill")
                            .foregroundColor(.white)
                            .font(.system(size: 14))
                    )
                
                Text("Order History")
                    .font(.system(size: 16, weight: .semibold))
                
                Spacer()
                
                Text("\(viewModel.orders.count) Orders")
                    .font(.system(size: 14))
                    .foregroundColor(.green)
            }
            
            Text("Track your past and current orders")
                .font(.system(size: 14))
                .foregroundColor(.green)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Orders List Section
    var ordersListSection: some View {
        VStack(spacing: 16) {
            ForEach(viewModel.orders) { order in
                orderCard(order)
            }
            
            if !viewModel.orders.isEmpty {
                Text("End of order history")
                    .font(.system(size: 13))
                    .foregroundColor(.green.opacity(0.7))
                    .padding(.top, 10)
            }
        }
    }
    
    // MARK: - Order Card
    func orderCard(_ order: OrderDetails) -> some View {
        let status = viewModel.getOrderStatus(from: order.status)
        
        return VStack(spacing: 0) {
            // Status Header
            HStack(spacing: 12) {
                Circle()
                    .stroke(status.color.opacity(0.3), lineWidth: 4)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: status.icon)
                            .foregroundColor(status.color)
                            .font(.system(size: 16))
                    )
                
                Text(status.title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(status.color)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(status.color.opacity(0.15))
                    .cornerRadius(16)
                
                Spacer()
                
                Text("Order #\(order.id)")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            .padding(.bottom, 12)
            
            // Order Details
            HStack(spacing: 12) {
                // Product Image
                AsyncImage(url: URL(string: order.product_image)) { phase in
                    switch phase {
                    case .empty:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .overlay(
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .green))
                            )
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    case .failure:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .overlay(
                                Image(systemName: "photo")
                                    .foregroundColor(.gray)
                            )
                    @unknown default:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                    }
                }
                .frame(width: 60, height: 60)
                .cornerRadius(10)
                .clipped()
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(order.product_name.capitalized)
                        .font(.system(size: 16, weight: .semibold))
                    
                    HStack {
                        Text("Qty: \(order.quantity)")
                            .font(.system(size: 13))
                            .foregroundColor(.gray)
                        
                        Spacer()
                        
                        Text("₹\(Int(order.price))")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.green)
                    }
                    
                    Text("Ordered on \(formatDate(order.order_date))")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
            }
            
            // Address
            HStack(spacing: 8) {
                Image(systemName: "location.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.green)
                
                Text(order.address)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                    .lineLimit(1)
                
                Spacer()
            }
            .padding(.top, 10)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Date Formatter
    func formatDate(_ dateString: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "MMM dd, yyyy"
        
        if let date = inputFormatter.date(from: dateString) {
            return outputFormatter.string(from: date)
        }
        return dateString
    }
}
