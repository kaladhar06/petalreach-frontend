//
//  GrowerLoginViewModel.swift
//  PetalReach
//
//  Created by SAIL on 03/01/26.
//

import SwiftUI
import Combine

// MARK: - Response Model
struct GrowerLoginResponse: Codable {
    let success: Bool
    let message: String
    let grower: Grower?
}

struct Grower: Codable {
    let id: Int
    let email: String
}

// MARK: - ViewModel
@MainActor
final class GrowerLoginViewModel: ObservableObject {
    
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showAlert = false
    @Published var loggedInGrowerId: Int?
    
    private var cancellables = Set<AnyCancellable>()
    
    func login(
        email: String,
        password: String,
        completion: @escaping (_ success: Bool, _ message: String, _ growerId: Int?) -> Void
    ) {
        guard let url = URL(string: ServiceApi.growerlogin) else {
            let msg = "Invalid URL"
            errorMessage = msg
            showAlert = true
            completion(false, msg, nil)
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
                    completion(false, msg, nil)
                    return
                }
                
                guard let data = data else {
                    let msg = "No response from server"
                    self?.errorMessage = msg
                    self?.showAlert = true
                    completion(false, msg, nil)
                    return
                }
                
                // Debug: Print raw response
                if let rawResponse = String(data: data, encoding: .utf8) {
                    print("Grower Login Response: \(rawResponse)")
                }
                
                do {
                    let decoded = try JSONDecoder().decode(GrowerLoginResponse.self, from: data)
                    
                    if decoded.success {
                        let growerId = decoded.grower?.id
                        self?.loggedInGrowerId = growerId
                        completion(true, decoded.message, growerId)
                    } else {
                        self?.errorMessage = decoded.message
                        self?.showAlert = true
                        completion(false, decoded.message, nil)
                    }
                } catch {
                    let msg = "Invalid server response"
                    self?.errorMessage = msg
                    self?.showAlert = true
                    completion(false, msg, nil)
                }
            }
        }
        .resume()
    }
}
