import SwiftUI
import Foundation

@MainActor
final class SellerDashboardViewModel: ObservableObject {

    @Published var activeListings: [FlowerList] = []
    @Published var outOfStock: [Flower] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    // MARK: Fetch Flowers
    func fetchFlowers(completion: @escaping (_ success: Bool, _ message: String?) -> Void) {

        guard let url = URL(
            string: "\(ServiceApi.getflower)"
        ) else {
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
                    completion(false, error.localizedDescription)
                    return
                }

                guard let data = data else {
                    self.errorMessage = "No response from server"
                    completion(false, "No response from server")
                    return
                }

                do {
                    let decoded = try JSONDecoder()
                        .decode(FlowerResponse.self, from: data)

                    self.activeListings = decoded.data
                  

                    completion(true, nil)

                } catch {
                    self.errorMessage = "Invalid server response"
                    completion(false, "Invalid server response")
                }
            }
        }.resume()
    }

    

    // MARK: Delete Flower
    func deleteFlower(id: Int, completion: @escaping () -> Void) {
        // Using DELETE method with flower_id in query string
        guard let url = URL(string: "\(ServiceApi.deleteflower)?flower_id=\(id)") else {
            print("❌ Invalid delete URL")
            completion()
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        
        print("🗑️ Deleting flower with ID: \(id)")
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("❌ Delete error: \(error.localizedDescription)")
                    completion()
                    return
                }
                
                if let data = data, let responseString = String(data: data, encoding: .utf8) {
                    print("✅ Delete response: \(responseString)")
                }
                
                completion()
            }
        }.resume()
    }
}


struct FlowerResponse: Codable {
    let status: Bool
    let message: String
    let data: [FlowerList]
}
struct FlowerList: Codable ,Hashable, Identifiable{
    let id: Int
    let flowerName: String
    let availableQuantityKg: String
    let pricePerKg: String
    let state: String
    let district: String
    let village: String
    let status: String
    let createdAt: String
    let stockStatus: Int
    let contactPhone: String
    let imagePath: String
    let videoPath: String?
    let updatedAt: String

    enum CodingKeys: String, CodingKey {
        case id
        case flowerName = "flower_name"
        case availableQuantityKg = "available_quantity_kg"
        case pricePerKg = "price_per_kg"
        case state
        case district
        case village
        case status
        case createdAt = "created_at"
        case stockStatus = "stock_status"
        case contactPhone = "contact_phone"
        case imagePath = "image_path"
        case videoPath = "video_path"
        case updatedAt = "updated_at"
    }
    
    // Computed property to get the full image URL
    var displayImageURL: String {
        if imagePath.hasPrefix("http") {
            return imagePath
        }
        return ServiceApi.baseURL + imagePath
    }
}
