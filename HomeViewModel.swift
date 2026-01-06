//
//  HomeViewModel.swift
//  PetalReach
//
//  Created by SAIL on 02/01/26.
//

import SwiftUI
import Combine

// MARK: - API Response Model (matches getgrower.php format)
struct HomeFlowerResponse: Codable {
    let status: Bool
    let message: String
    let out_of_stock_alerts: [HomeFlower]?
    let active_listings: [HomeFlower]?
    // Alternative format from userhome.php
    let count: Int?
    let data: [HomeFlower]?
}

// MARK: - Flower Model (unified model that works with both APIs)
struct HomeFlower: Codable, Identifiable {
    let id: Int
    let flower_name: String
    let flower_image: String?
    let price: String?
    let price_per_kg: String?
    let stock: Int?
    let status: String?
    let in_stock: String?
    let seller_name: String?
    let grower_id: Int?
    let category: String?
    let rating: String?
    let total_reviews: Int?
    let image_url: String?
    let unit: String?
    let created_at: String?
    
    // Computed property to get the display image
    var displayImage: String {
        return flower_image ?? image_url ?? ""
    }
    
    // Computed property to get display price
    var displayPrice: String {
        return price ?? price_per_kg ?? "0"
    }
    
    // Computed property for stock status
    var stockStatus: String {
        if let inStock = in_stock {
            return inStock
        }
        if let stockInt = stock {
            return stockInt > 0 ? "In Stock" : "Out of Stock"
        }
        return status ?? "Available"
    }
}

// MARK: - ViewModel
@MainActor
final class HomeViewModel: ObservableObject {

    @Published var flowers: [HomeFlower] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showAlert = false

    private var cancellables = Set<AnyCancellable>()

    // MARK: Fetch Flowers from userhome API
    
    @Published var activeListings: [FlowerList] = []
    @Published var outOfStock: [Flower] = []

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
                  

                    completion(true, decoded.message)

                } catch {
                    self.errorMessage = "Invalid server response"
                    completion(false, "Invalid server response")
                }
            }
        }.resume()
    }

    
    
    func fetchFlowers(
        search: String = "",
        completion: @escaping (_ success: Bool, _ message: String) -> Void
    ) {
        guard let url = URL(string: ServiceApi.userhome) else {
            let msg = "Invalid URL"
            errorMessage = msg
            showAlert = true
            completion(false, msg)
            return
        }

        let parameters: [String: String] = [
            "search": search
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

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false

                if let error = error {
                    let msg = error.localizedDescription
                    self?.errorMessage = msg
                    print("HomeView API Error: \(msg)")
                    completion(false, msg)
                    return
                }

                guard let data = data else {
                    let msg = "No response from server"
                    self?.errorMessage = msg
                    completion(false, msg)
                    return
                }
                
                // Print raw response for debugging
                if let responseString = String(data: data, encoding: .utf8) {
                    print("HomeView API Response: \(responseString)")
                }

                do {
                    let decoded = try JSONDecoder().decode(HomeFlowerResponse.self, from: data)

                    // Handle both API formats
                    if let activeListings = decoded.active_listings {
                        // Format from getgrower.php style
                        self?.flowers = activeListings
                        completion(true, "Loaded \(activeListings.count) flowers")
                    } else if let flowerData = decoded.data {
                        // Format from userhome.php style
                        self?.flowers = flowerData
                        completion(true, "Loaded \(flowerData.count) flowers")
                    } else if decoded.status {
                        self?.flowers = []
                        completion(true, "No flowers found")
                    } else {
                        let msg = decoded.message
                        self?.errorMessage = msg
                        completion(false, msg)
                    }
                } catch {
                    let msg = "Invalid server response: \(error.localizedDescription)"
                    self?.errorMessage = msg
                    print("HomeView Decode Error: \(error)")
                    completion(false, msg)
                }
            }
        }
        .resume()
    }
    
    // MARK: Fetch from getgrower API (same API as GrowerHome uses)
    func fetchFromGrowerAPI(completion: @escaping (_ success: Bool, _ message: String) -> Void) {
        guard let url = URL(string: "\(ServiceApi.getgrower)?grower_id=0") else {
            completion(false, "Invalid URL")
            return
        }
        
        isLoading = true
        
        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    completion(false, error.localizedDescription)
                    return
                }
                
                guard let data = data else {
                    completion(false, "No response")
                    return
                }
                
                do {
                    let decoded = try JSONDecoder().decode(HomeFlowerResponse.self, from: data)
                    if let listings = decoded.active_listings {
                        self?.flowers = listings
                        completion(true, "Loaded \(listings.count)")
                    }
                } catch {
                    print("Decode error: \(error)")
                    completion(false, "Parse error")
                }
            }
        }.resume()
    }
}
