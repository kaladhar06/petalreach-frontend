import SwiftUI
import Combine

@MainActor
final class EditProfileViewModel: ObservableObject {

    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showAlert = false
    
    // UserDefaults keys
    static let nameKey = "userName"
    static let emailKey = "userEmail"
    static let phoneKey = "userPhone"

    func saveProfile(
        name: String,
        email: String,
        phone: String,
        completion: @escaping (_ success: Bool, _ message: String) -> Void
    ) {

        guard let url = URL(string: ServiceApi.editprofile) else {
            let msg = "Invalid URL"
            errorMessage = msg
            showAlert = true
            completion(false, msg)
            return
        }

        let parameters: [String: String] = [
            "name": name,
            "email": email,
            "phone": phone
        ]

        let bodyString = parameters
            .map {
                "\($0.key)=\($0.value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
            }
            .joined(separator: "&")

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded",
                         forHTTPHeaderField: "Content-Type")
        request.httpBody = bodyString.data(using: .utf8)

        isLoading = true
        errorMessage = nil

        URLSession.shared.dataTask(with: request) { [weak self] data, _, error in
            DispatchQueue.main.async {
                self?.isLoading = false

                if let error = error {
                    let msg = error.localizedDescription
                    self?.errorMessage = msg
                    self?.showAlert = true
                    completion(false, msg)
                    return
                }

                guard let data = data else {
                    let msg = "No response from server"
                    self?.errorMessage = msg
                    self?.showAlert = true
                    completion(false, msg)
                    return
                }

                do {
                    let decoded = try JSONDecoder()
                        .decode(EditProfileResponse.self, from: data)

                    if decoded.status {
                        // Save to UserDefaults locally
                        UserDefaults.standard.set(name, forKey: EditProfileViewModel.nameKey)
                        UserDefaults.standard.set(email, forKey: EditProfileViewModel.emailKey)
                        UserDefaults.standard.set(phone, forKey: EditProfileViewModel.phoneKey)
                        
                        completion(true, decoded.message)
                    } else {
                        self?.errorMessage = decoded.message
                        self?.showAlert = true
                        completion(false, decoded.message)
                    }
                } catch {
                    // Even if API fails, save locally
                    UserDefaults.standard.set(name, forKey: EditProfileViewModel.nameKey)
                    UserDefaults.standard.set(email, forKey: EditProfileViewModel.emailKey)
                    UserDefaults.standard.set(phone, forKey: EditProfileViewModel.phoneKey)
                    
                    completion(true, "Profile saved locally")
                }
            }
        }
        .resume()
    }
}
struct EditProfileResponse: Codable {
    let status: Bool
    let message: String
}
