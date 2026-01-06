//
//  FlowerDataManager.swift
//  PetalReach
//
//  Shared data manager to pass flower data between views
//

import SwiftUI
import Combine

// MARK: - Cart Item Model
struct CartItem: Codable, Identifiable {
    var id: Int { flower.id }
    let flower: FlowerList
    var quantity: Int
    
    var pricePerKg: Double {
        Double(flower.pricePerKg) ?? 0
    }
    
    var subtotal: Double {
        pricePerKg * Double(quantity)
    }
}

// MARK: - Shared Data Manager (Singleton)
class FlowerDataManager: ObservableObject {
    static let shared = FlowerDataManager()
    
    // The flower ID from addflower API response
    @Published var currentFlowerId: Int = 0
    
    // Flower details to be passed to Stock screen
    @Published var currentFlowerName: String = ""
    @Published var currentFlowerPrice: String = ""
    @Published var currentGrowerId: Int = 3  // Default grower ID
    
    // Flag to trigger refresh in HomeView and GrowerHome
    @Published var shouldRefreshHome: Bool = false
    @Published var shouldRefreshGrowerHome: Bool = false
    
    // Recently viewed flowers
    @Published var recentlyViewedFlowers: [FlowerList] = []
    
    // Cart items
    @Published var cartItems: [CartItem] = []
    
    private let recentlyViewedKey = "recentlyViewedFlowers"
    private let cartKey = "cartItems"
    private let maxRecentItems = 10
    
    private init() {
        loadRecentlyViewed()
        loadCart()
    }
    
    // Call this after successful publish
    func notifyPublishComplete() {
        shouldRefreshHome = true
        shouldRefreshGrowerHome = true
    }
    
    // Reset flags after views refresh
    func resetRefreshFlags() {
        shouldRefreshHome = false
        shouldRefreshGrowerHome = false
    }
    
    // MARK: - Cart Management
    
    var cartCount: Int {
        cartItems.count
    }
    
    var cartSubtotal: Double {
        cartItems.reduce(0) { $0 + $1.subtotal }
    }
    
    var deliveryFee: Double {
        cartItems.isEmpty ? 0 : 50
    }
    
    var cartTotal: Double {
        cartSubtotal + deliveryFee
    }
    
    func addToCart(_ flower: FlowerList, quantity: Int = 1) {
        // Check if flower already in cart
        if let index = cartItems.firstIndex(where: { $0.flower.id == flower.id }) {
            // Update quantity
            cartItems[index].quantity += quantity
        } else {
            // Add new item
            cartItems.append(CartItem(flower: flower, quantity: quantity))
        }
        saveCart()
    }
    
    func removeFromCart(_ flowerId: Int) {
        cartItems.removeAll { $0.flower.id == flowerId }
        saveCart()
    }
    
    func updateQuantity(for flowerId: Int, quantity: Int) {
        if let index = cartItems.firstIndex(where: { $0.flower.id == flowerId }) {
            if quantity <= 0 {
                cartItems.remove(at: index)
            } else {
                cartItems[index].quantity = quantity
            }
            saveCart()
        }
    }
    
    func clearCart() {
        cartItems = []
        UserDefaults.standard.removeObject(forKey: cartKey)
    }
    
    private func saveCart() {
        do {
            let data = try JSONEncoder().encode(cartItems)
            UserDefaults.standard.set(data, forKey: cartKey)
        } catch {
            print("❌ Failed to save cart: \(error)")
        }
    }
    
    private func loadCart() {
        guard let data = UserDefaults.standard.data(forKey: cartKey) else { return }
        do {
            cartItems = try JSONDecoder().decode([CartItem].self, from: data)
        } catch {
            print("❌ Failed to load cart: \(error)")
        }
    }
    
    // MARK: - Recently Viewed Management
    
    func addToRecentlyViewed(_ flower: FlowerList) {
        // Remove if already exists (to move to front)
        recentlyViewedFlowers.removeAll { $0.id == flower.id }
        
        // Add to beginning
        recentlyViewedFlowers.insert(flower, at: 0)
        
        // Keep only the most recent items
        if recentlyViewedFlowers.count > maxRecentItems {
            recentlyViewedFlowers = Array(recentlyViewedFlowers.prefix(maxRecentItems))
        }
        
        // Save to UserDefaults
        saveRecentlyViewed()
    }
    
    func clearRecentlyViewed() {
        recentlyViewedFlowers = []
        UserDefaults.standard.removeObject(forKey: recentlyViewedKey)
    }
    
    private func saveRecentlyViewed() {
        do {
            let data = try JSONEncoder().encode(recentlyViewedFlowers)
            UserDefaults.standard.set(data, forKey: recentlyViewedKey)
        } catch {
            print("❌ Failed to save recently viewed: \(error)")
        }
    }
    
    private func loadRecentlyViewed() {
        guard let data = UserDefaults.standard.data(forKey: recentlyViewedKey) else { return }
        do {
            recentlyViewedFlowers = try JSONDecoder().decode([FlowerList].self, from: data)
        } catch {
            print("❌ Failed to load recently viewed: \(error)")
        }
    }
}
