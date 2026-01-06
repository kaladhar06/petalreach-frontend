//
//  LoginViewModel.swift
//  PetalReach
//
//  Created by SAIL on 30/12/25.
//
import SwiftUI
import Combine
// MARK: - ViewModel (Combine)
@MainActor
final class LoginViewModel: ObservableObject {

    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showAlert = false

    private var cancellables = Set<AnyCancellable>()
    func login(
        email: String,
        password: String,
        completion: @escaping (_ success: Bool, _ message: String) -> Void
    ) {
        guard let url = URL(string: ServiceApi.Login) else {
            let msg = "Invalid URL"
            errorMessage = msg
            showAlert = true
            completion(false, msg)
            return
        }

        // ✅ PHP expected keys
        let parameters: [String: String] = [
            "email": email,
            "password": password
        ]

        // ✅ Encode as x-www-form-urlencoded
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

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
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
                    let decoded = try JSONDecoder().decode(LoginResponse.self, from: data)

                    if decoded.success {
                        completion(true, decoded.message)
                    } else {
                        self?.errorMessage = decoded.message
                        self?.showAlert = true
                        completion(false, decoded.message)
                    }
                } catch {
                    let msg = "Invalid server response"
                    self?.errorMessage = msg
                    self?.showAlert = true
                    completion(false, msg)
                }
            }
        }
        .resume()
    }

}


struct LoginResponse: Codable {
    let success: Bool
    let message: String
    let user: User?
}

struct User: Codable {
    let id: Int
    let email: String
}
