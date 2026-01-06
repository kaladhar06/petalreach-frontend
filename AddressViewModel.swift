import Foundation
import Combine

final class AddressViewModel: ObservableObject {

    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showAlert = false

    func saveAddress(
        userId: Int,
        fullName: String,
        phone: String,
        street: String,
        city: String,
        pincode: String,
        completion: @escaping (Bool, String) -> Void
    ) {
        // Build URL with query parameters
        let params = "user_id=\(userId)&full_name=\(fullName)&phone=\(phone)&street=\(street)&city=\(city)&pincode=\(pincode)"
        let urlString = "\(ServiceApi.address)?\(params.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? params)"
        
        print("📍 Saving address: \(urlString)")
        
        guard let url = URL(string: urlString) else {
            completion(false, "Invalid URL")
            return
        }

        isLoading = true
        errorMessage = nil

        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            DispatchQueue.main.async {
                self?.isLoading = false

                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    self?.showAlert = true
                    completion(false, error.localizedDescription)
                    return
                }

                guard let data = data,
                      let responseString = String(data: data, encoding: .utf8) else {
                    self?.errorMessage = "No response"
                    self?.showAlert = true
                    completion(false, "No response")
                    return
                }

                print("📍 Response: \(responseString)")
                
                // Simple check - if response contains "success":true, it worked
                if responseString.contains("\"success\":true") || responseString.contains("\"success\": true") {
                    print("✅ Address saved!")
                    completion(true, "Address saved successfully!")
                } else {
                    self?.errorMessage = "Failed to save address"
                    self?.showAlert = true
                    completion(false, "Failed to save address")
                }
            }
        }.resume()
    }
}
