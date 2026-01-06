import Foundation
import UIKit

final class StockViewModel: ObservableObject {

    @Published var isLoading = false
    @Published var errorMessage: String?

    // MARK: - Submit Stock with Images (Multipart Upload)
    func submitStockWithImages(
        flowerId: Int,
        stockStatus: Bool,
        contactPhone: String,
        action: String,
        images: [UIImage],
        completion: @escaping (Bool, String) -> Void
    ) {
        guard let url = URL(string: ServiceApi.stock) else {
            completion(false, "Invalid URL")
            return
        }

        // Create multipart form data
        let boundary = "Boundary-\(UUID().uuidString)"
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()

        // Add text fields
        let textFields: [String: String] = [
            "flower_id": "\(flowerId)",
            "stock_status": stockStatus ? "1" : "0",
            "contact_phone": contactPhone,
            "action": action,
            "image_path": images.isEmpty ? "none" : "uploaded"  // Satisfy PHP requirement
        ]

        for (key, value) in textFields {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }

        // Add images
        for (index, image) in images.enumerated() {
            if let imageData = image.jpegData(compressionQuality: 0.7) {
                let filename = "flower_image_\(index).jpg"
                body.append("--\(boundary)\r\n".data(using: .utf8)!)
                body.append("Content-Disposition: form-data; name=\"images[]\"; filename=\"\(filename)\"\r\n".data(using: .utf8)!)
                body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
                body.append(imageData)
                body.append("\r\n".data(using: .utf8)!)
            }
        }

        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        request.httpBody = body

        DispatchQueue.main.async {
            self.isLoading = true
        }

        print("📤 Uploading \(images.count) images for flower ID: \(flowerId)")

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
            }

            if let error = error {
                print("❌ Upload error: \(error.localizedDescription)")
                completion(false, error.localizedDescription)
                return
            }

            guard let data = data else {
                completion(false, "No response from server")
                return
            }

            // Debug: Print raw response
            if let responseString = String(data: data, encoding: .utf8) {
                print("📥 Server response: \(responseString)")
            }

            do {
                let decoded = try JSONDecoder().decode(PublishResponse.self, from: data)
                if decoded.status {
                    print("✅ Publish successful!")
                }
                completion(decoded.status, decoded.message)
            } catch {
                print("❌ Decode error: \(error)")
                completion(false, "Invalid server response")
            }
        }.resume()
    }
    
    // MARK: - Legacy Submit (without images - for drafts)
    func submitStock(
        flowerId: Int,
        stockStatus: Bool,
        contactPhone: String,
        action: String,
        completion: @escaping (Bool, String) -> Void
    ) {
        // Call the new function with empty images array
        submitStockWithImages(
            flowerId: flowerId,
            stockStatus: stockStatus,
            contactPhone: contactPhone,
            action: action,
            images: [],
            completion: completion
        )
    }
}

struct PublishResponse: Codable {
    let status: Bool
    let message: String
}
