import Foundation

// MARK: - Order Response Model
struct PlaceOrderResponse: Codable {
    let success: Bool
    let message: String
    let order_id: Int?
    let order_details: OrderDetails?
}

struct OrderDetails: Codable, Identifiable {
    let id: Int
    let user_id: Int
    let product_name: String
    let product_image: String
    let order_date: String
    let price: Double
    let status: String
    let address: String
    let quantity: Int
}

// MARK: - Get Orders Response
struct GetOrdersResponse: Codable {
    let success: Bool
    let message: String?
    let orders: [OrderDetails]?
}

// MARK: - Order Journey ViewModel
class OrderJourneyViewModel: ObservableObject {
    
    @Published var orders: [OrderDetails] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var orderPlacedSuccess: Bool = false
    
    // MARK: - Place Order
    func placeOrder(
        userId: Int,
        productName: String,
        productImage: String,
        price: Double,
        address: String,
        quantity: Int,
        completion: @escaping (Bool, String) -> Void
    ) {
        print("🛒 Placing order...")
        print("   userId: \(userId)")
        print("   productName: \(productName)")
        print("   price: \(price)")
        print("   quantity: \(quantity)")
        
        guard let url = URL(string: ServiceApi.placeorder) else {
            completion(false, "Invalid URL")
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let parameters = [
            "user_id": "\(userId)",
            "product_name": productName,
            "product_image": productImage,
            "price": "\(price)",
            "address": address,
            "quantity": "\(quantity)"
        ]
        
        let bodyString = parameters.map { "\($0.key)=\($0.value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")" }
            .joined(separator: "&")
        request.httpBody = bodyString.data(using: .utf8)
        
        print("🛒 Request body: \(bodyString)")
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    print("❌ Place order error: \(error.localizedDescription)")
                    completion(false, error.localizedDescription)
                    return
                }
                
                guard let data = data else {
                    self?.errorMessage = "No data received"
                    completion(false, "No data received")
                    return
                }
                
                // Print raw response
                if let responseString = String(data: data, encoding: .utf8) {
                    print("🛒 Place order response: \(responseString)")
                }
                
                do {
                    let result = try JSONDecoder().decode(PlaceOrderResponse.self, from: data)
                    if result.success {
                        self?.orderPlacedSuccess = true
                        print("✅ Order placed successfully! Order ID: \(result.order_id ?? 0)")
                        completion(true, result.message)
                    } else {
                        self?.errorMessage = result.message
                        print("❌ Order failed: \(result.message)")
                        completion(false, result.message)
                    }
                } catch {
                    self?.errorMessage = "Failed to parse response"
                    print("❌ Parse error: \(error)")
                    completion(false, "Failed to parse response: \(error.localizedDescription)")
                }
            }
        }.resume()
    }
    
    // MARK: - Fetch Orders (Your Journey)
    func fetchOrders(userId: Int) {
        let urlString = "\(ServiceApi.yourjourney)?user_id=\(userId)"
        print("📦 Fetching orders from: \(urlString)")
        
        guard let url = URL(string: urlString) else {
            errorMessage = "Invalid URL"
            print("❌ Invalid URL: \(urlString)")
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    print("❌ Network error: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data else {
                    self?.errorMessage = "No data received"
                    print("❌ No data received")
                    return
                }
                
                // Print raw response for debugging
                if let responseString = String(data: data, encoding: .utf8) {
                    print("📦 Order API Response: \(responseString)")
                }
                
                do {
                    let result = try JSONDecoder().decode(GetOrdersResponse.self, from: data)
                    print("📦 Decoded - success: \(result.success), orders count: \(result.orders?.count ?? 0)")
                    if result.success, let orders = result.orders {
                        self?.orders = orders
                        print("✅ Loaded \(orders.count) orders")
                    } else {
                        self?.errorMessage = result.message ?? "Failed to fetch orders"
                        print("⚠️ API returned: \(result.message ?? "no message")")
                    }
                } catch {
                    self?.errorMessage = "Failed to parse response"
                    print("❌ Decode error: \(error)")
                }
            }
        }.resume()
    }
    
    // MARK: - Get Status Enum from String
    func getOrderStatus(from statusString: String) -> OrderStatusType {
        switch statusString.lowercased() {
        case "order placed", "processing":
            return .processing
        case "shipped":
            return .shipped
        case "delivered":
            return .delivered
        case "cancelled":
            return .cancelled
        default:
            return .processing
        }
    }
}
