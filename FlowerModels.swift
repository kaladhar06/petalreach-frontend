//
//  FlowerModels.swift
//  PetalReach
//
//  Created by SAIL on 31/12/25.
//

import Foundation




// MARK: - Main API Response
struct FlowerListResponse: Codable {
    let status: Bool
    let message: String
    let out_of_stock_alerts: [Flower]
    let active_listings: [Flower]
}

// MARK: - Flower Model
struct Flower: Codable, Identifiable {
    let id: Int
    let grower_id: Int
    let flower_name: String
    let flower_image: String?
    let price: String        // "40.00" string ga vastondi
    let unit: String?
    let stock: Int
    let status: String
    let created_at: String
}




struct CommonResponse: Codable {
    let status: Bool?
    let message: String
}
