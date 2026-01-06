//
//  recentlyview.swift
//  PetalReach
//
//  Created by SAIL on 19/12/25.
//
import SwiftUI

struct RecentlyViewedView: View {
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    @Binding var path: NavigationPath
    @ObservedObject private var dataManager = FlowerDataManager.shared
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                
                // Header
                HStack {
                    Text("Recently Viewed")
                        .font(.headline)
                    
                    Spacer()
                    
                    if !dataManager.recentlyViewedFlowers.isEmpty {
                        Button("Clear All") {
                            dataManager.clearRecentlyViewed()
                        }
                        .font(.caption)
                        .foregroundColor(.red)
                    }
                }
                .padding(.horizontal)
                
                if dataManager.recentlyViewedFlowers.isEmpty {
                    // Empty state
                    VStack(spacing: 16) {
                        Image(systemName: "eye.slash")
                            .font(.system(size: 50))
                            .foregroundColor(.gray.opacity(0.5))
                        
                        Text("No recently viewed flowers")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        
                        Text("Flowers you view will appear here")
                            .font(.caption)
                            .foregroundColor(.gray.opacity(0.7))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 60)
                } else {
                    // Grid of recently viewed flowers
                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(dataManager.recentlyViewedFlowers, id: \.id) { flower in
                            Button {
                                path.append(AppRoute.productdetail(flower))
                            } label: {
                                recentFlowerCard(flower)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.top)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Recently Viewed")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Recent Flower Card
    @ViewBuilder
    func recentFlowerCard(_ flower: FlowerList) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            
            ZStack(alignment: .topLeading) {
                AsyncImage(url: URL(string: ServiceApi.baseURL + flower.imagePath)) { phase in
                    switch phase {
                    case .empty:
                        ProgressView()
                            .frame(height: 120)
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(height: 120)
                            .clipped()
                            .cornerRadius(14)
                    case .failure:
                        Image(systemName: "photo")
                            .resizable()
                            .scaledToFit()
                            .frame(height: 60)
                            .foregroundColor(.gray)
                            .frame(height: 120)
                    @unknown default:
                        EmptyView()
                    }
                }
                
                Text(flower.stockStatus == 1 ? "In Stock" : "Out of Stock")
                    .font(.caption2)
                    .foregroundColor(flower.stockStatus == 1 ? .green : .red)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(flower.stockStatus == 1 ? Color.green.opacity(0.15) : Color.red.opacity(0.15))
                    .cornerRadius(8)
                    .padding(8)
            }
            
            Text(flower.flowerName)
                .font(.subheadline)
                .fontWeight(.semibold)
                .lineLimit(1)
            
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .font(.caption)
                    .foregroundColor(.orange)
                
                Text("4.5")
                    .font(.caption)
                
                Text("(23)")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            HStack(spacing: 4) {
                Text("₹\(flower.pricePerKg)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.green)
                
                Text("/kg")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            HStack(spacing: 8) {
                Image(systemName: "mappin.circle.fill")
                    .foregroundColor(.gray)
                
                Text("\(flower.village), \(flower.district)")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(1)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(18)
        .shadow(color: .black.opacity(0.05), radius: 8)
    }
}
