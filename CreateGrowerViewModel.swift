//
//  CreateGrowerViewModel.swift
//  PetalReach
//
//  Created by SAIL on 03/01/26.
//

import SwiftUI
import Combine

// MARK: - Response Model
struct GrowerSignupResponse: Codable {
    let status: String
    let message: String
}

// MARK: - ViewModel
@MainActor
final class CreateGrowerViewModel: ObservableObject {
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showAlert = false
    
    private var cancellables = Set<AnyCancellable>()
    
    func createGrowerAccount(
        fullName: String,
        phone: String,
        email: String,
        password: String,
        completion: @escaping (_ success: Bool, _ message: String) -> Void
    ) {
        guard let url = URL(string: ServiceApi.growercreate) else {
            let msg = "Invalid URL"
            errorMessage = msg
            showAlert = true
            completion(false, msg)
            return
        }
        
        // ✅ PHP expected keys (matching your PHP backend)
        let parameters: [String: String] = [
            "full_name": fullName,
            "phone": phone,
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
                
                // Debug: Print raw response
                if let rawResponse = String(data: data, encoding: .utf8) {
                    print("Server Response: \(rawResponse)")
                }
                
                do {
                    let decoded = try JSONDecoder().decode(GrowerSignupResponse.self, from: data)
                    
                    if decoded.status.lowercased() == "success" {
                        completion(true, decoded.message)
                    } else {
                        self?.errorMessage = decoded.message
                        self?.showAlert = true
                        completion(false, decoded.message)
                    }
                } catch {
                    // Fallback: Check if it's a plain text response
                    if let plainText = String(data: data, encoding: .utf8) {
                        if plainText.lowercased().contains("success") {
                            completion(true, plainText)
                        } else {
                            self?.errorMessage = plainText
                            self?.showAlert = true
                            completion(false, plainText)
                        }
                    } else {
                        let msg = "Invalid server response"
                        self?.errorMessage = msg
                        self?.showAlert = true
                        completion(false, msg)
                    }
                }
            }
        }
        .resume()
    }
}
