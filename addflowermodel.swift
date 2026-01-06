import SwiftUI
import Combine
import UIKit

@MainActor
final class AddFlowerViewModel: ObservableObject {

    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showAlert = false
    @Published var lastAddedFlowerId: Int = 0

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Add Flower With Media (Images + Video)
    func addFlowerWithMedia(
        growerId: Int,
        flowerName: String,
        quantityKg: String,
        pricePerKg: String,
        state: String,
        district: String,
        village: String,
        contactPhone: String,
        stockStatus: Int,
        image: UIImage?,          // ✅ single image
        videoData: Data?,
        completion: @escaping (_ success: Bool, _ message: String, _ flowerId: Int) -> Void
    ) {

        guard let url = URL(string: ServiceApi.addflower) else {
            completion(false, "Invalid URL", 0)
            return
        }

        let boundary = UUID().uuidString
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()

        // MARK: - Text Fields
        let fields: [String: String] = [
            "grower_id": "\(growerId)",
            "flower_name": flowerName,
            "available_quantity_kg": quantityKg,
            "price_per_kg": pricePerKg,
            "state": state,
            "district": district,
            "village": village,
            "contact_phone": contactPhone,
            "stock_status": "\(stockStatus)",
            "status": "ACTIVE"
        ]

        for (key, value) in fields {
            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n")
            body.append("\(value)\r\n")
        }

        // MARK: - Image Upload (IMPORTANT: name = image)
        if let image = image,
           let imageData = image.jpegData(compressionQuality: 0.7) {

            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"image\"; filename=\"flower.jpg\"\r\n")
            body.append("Content-Type: image/jpeg\r\n\r\n")
            body.append(imageData)
            body.append("\r\n")
        }

        // MARK: - Video Upload (optional)
        if let videoData = videoData {
            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"video\"; filename=\"video.mp4\"\r\n")
            body.append("Content-Type: video/mp4\r\n\r\n")
            body.append(videoData)
            body.append("\r\n")
        }

        body.append("--\(boundary)--\r\n")
        request.httpBody = body

        URLSession.shared.dataTask(with: request) { data, _, error in

            DispatchQueue.main.async {

                if let error = error {
                    completion(false, error.localizedDescription, 0)
                    return
                }

                guard let data = data else {
                    completion(false, "No response", 0)
                    return
                }

                print("API Response:", String(data: data, encoding: .utf8) ?? "")

                do {
                    let decoded = try JSONDecoder().decode(AddFlowerResponse.self, from: data)

                    if decoded.status {
                        completion(true, decoded.message, decoded.flower_id ?? 0)
                    } else {
                        completion(false, decoded.message, 0)
                    }

                } catch {
                    completion(false, "Invalid JSON response", 0)
                }
            }

        }.resume()
    }

}


extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}
