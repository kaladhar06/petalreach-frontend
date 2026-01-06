import Foundation
import Combine

// MARK: - Models
struct UserAddress: Codable, Identifiable, Hashable {
    let id: Int
    let userId: Int
    let fullName: String
    let phone: String
    let street: String
    let city: String
    let pincode: String
    let paymentMethod: String?
    let subtotal: String
    let deliveryFee: String
    let total: String
    let orderStatus: String
    let createdAt: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId = "user_id"
        case fullName = "full_name"
        case phone
        case street
        case city
        case pincode
        case paymentMethod = "payment_method"
        case subtotal
        case deliveryFee = "delivery_fee"
        case total
        case orderStatus = "order_status"
        case createdAt = "created_at"
    }
}

struct UserAddressResponse: Codable {
    let success: Bool
    let addresses: [UserAddress]?
    let message: String?
}

struct SaveAddressActionResponse: Codable {
    let success: Bool
    let message: String
    let addressId: Int?
    
    enum CodingKeys: String, CodingKey {
        case success
        case message
        case addressId = "address_id"
    }
}

// MARK: - ViewModel
@MainActor
final class SaveAddressViewModel: ObservableObject {
    
    @Published var savedAddresses: [UserAddress] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showAlert = false
    @Published var alertTitle = "Error"
    @Published var successMessage: String?
    
    // MARK: - Fetch Saved Addresses
    func fetchSavedAddresses(userId: Int, completion: @escaping (Bool, String?) -> Void) {
        guard let url = URL(string: "\(ServiceApi.address)?user_id=\(userId)") else {
            completion(false, "Invalid URL")
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        URLSession.shared.dataTask(with: url) { data, _, error in
            DispatchQueue.main.async {
                self.isLoading = false
                
                if let error = error {
                    self.errorMessage = error.localizedDescription
                    self.showAlert = true
                    completion(false, error.localizedDescription)
                    return
                }
                
                guard let data = data else {
                    let msg = "No response from server"
                    self.errorMessage = msg
                    self.showAlert = true
                    completion(false, msg)
                    return
                }
                
                // Debug: Print raw response
                if let responseString = String(data: data, encoding: .utf8) {
                    print("📍 Saved Addresses Response: \(responseString)")
                }
                
                do {
                    let decoded = try JSONDecoder().decode(UserAddressResponse.self, from: data)
                    
                    if decoded.success {
                        self.savedAddresses = decoded.addresses ?? []
                        completion(true, nil)
                    } else {
                        self.errorMessage = decoded.message ?? "Failed to fetch addresses"
                        self.showAlert = true
                        completion(false, decoded.message)
                    }
                } catch {
                    print("❌ Decode error: \(error)")
                    let msg = "Invalid server response"
                    self.errorMessage = msg
                    self.showAlert = true
                    completion(false, msg)
                }
            }
        }.resume()
    }
    
    // MARK: - Save New Address
    func saveAddress(
        userId: Int,
        fullName: String,
        phone: String,
        street: String,
        city: String,
        pincode: String,
        completion: @escaping (Bool, String) -> Void
    ) {
        guard let url = URL(string: ServiceApi.address) else {
            completion(false, "Invalid URL")
            return
        }
        
        let parameters: [String: String] = [
            "user_id": "\(userId)",
            "full_name": fullName,
            "phone": phone,
            "street": street,
            "city": city,
            "pincode": pincode
        ]
        
        let bodyString = parameters
            .map {
                "\($0.key)=\($0.value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
            }
            .joined(separator: "&")
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = bodyString.data(using: .utf8)
        
        isLoading = true
        errorMessage = nil
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            DispatchQueue.main.async {
                self.isLoading = false
                
                if let error = error {
                    self.errorMessage = error.localizedDescription
                    self.showAlert = true
                    completion(false, error.localizedDescription)
                    return
                }
                
                guard let data = data else {
                    let msg = "No response from server"
                    self.errorMessage = msg
                    self.showAlert = true
                    completion(false, msg)
                    return
                }
                
                // Debug: Print raw response
                if let responseString = String(data: data, encoding: .utf8) {
                    print("💾 Save Address Response: \(responseString)")
                }
                
                do {
                    let decoded = try JSONDecoder().decode(SaveAddressActionResponse.self, from: data)
                    
                    if decoded.success {
                        self.alertTitle = "Success"
                        self.successMessage = decoded.message
                        self.showAlert = true
                        completion(true, decoded.message)
                    } else {
                        self.alertTitle = "Error"
                        self.errorMessage = decoded.message
                        self.showAlert = true
                        completion(false, decoded.message)
                    }
                } catch {
                    print("❌ Decode error: \(error)")
                    let msg = "Invalid server response"
                    self.errorMessage = msg
                    self.showAlert = true
                    completion(false, msg)
                }
            }
        }.resume()
    }
    
    // MARK: - Delete Address
    func deleteAddress(addressId: Int, completion: @escaping (Bool, String) -> Void) {
        guard let url = URL(string: "\(ServiceApi.address)?address_id=\(addressId)") else {
            completion(false, "Invalid URL")
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        
        isLoading = true
        errorMessage = nil
        
        print("🗑️ Deleting address with ID: \(addressId)")
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            DispatchQueue.main.async {
                self.isLoading = false
                
                if let error = error {
                    self.errorMessage = error.localizedDescription
                    self.showAlert = true
                    completion(false, error.localizedDescription)
                    return
                }
                
                guard let data = data else {
                    let msg = "No response from server"
                    self.errorMessage = msg
                    self.showAlert = true
                    completion(false, msg)
                    return
                }
                
                // Debug: Print raw response
                if let responseString = String(data: data, encoding: .utf8) {
                    print("🗑️ Delete Address Response: \(responseString)")
                }
                
                do {
                    let decoded = try JSONDecoder().decode(SaveAddressActionResponse.self, from: data)
                    
                    if decoded.success {
                        // Remove the address from local array
                        self.savedAddresses.removeAll { $0.id == addressId }
                        self.alertTitle = "Success"
                        self.successMessage = decoded.message
                        self.showAlert = true
                        completion(true, decoded.message)
                    } else {
                        self.alertTitle = "Error"
                        self.errorMessage = decoded.message
                        self.showAlert = true
                        completion(false, decoded.message)
                    }
                } catch {
                    print("❌ Decode error: \(error)")
                    let msg = "Invalid server response"
                    self.errorMessage = msg
                    self.showAlert = true
                    completion(false, msg)
                }
            }
        }.resume()
    }
}
