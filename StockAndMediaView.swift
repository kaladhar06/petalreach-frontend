import SwiftUI
import PhotosUI
import AVKit
import UIKit

struct StockAndMediaView: View {

    @Binding var path: NavigationPath
    
    // Access shared data manager to get flower_id
    @ObservedObject var dataManager = FlowerDataManager.shared

    // MARK: Stock & Contact
    @State private var isInStock: Bool = true
    @State private var phoneNumber: String = ""

    // MARK: Media Picker
    @State private var selectedImages: [PhotosPickerItem] = []
    @State private var selectedVideo: PhotosPickerItem?

    @State private var imagePreviews: [UIImage] = []
    @State private var videoURL: URL?
    
    // MARK: ViewModel & Alerts
    @StateObject private var viewModel = StockViewModel()
    @State private var showSuccessAlert = false
    @State private var showErrorAlert = false
    @State private var alertMessage = ""

    var body: some View {
        VStack {
            ScrollView {
                VStack(spacing: 24) {
                    
                    // Show flower info from shared manager
                    if !dataManager.currentFlowerName.isEmpty {
                        cardView {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Adding Details For:")
                                    .font(.subheadline)
                                    .foregroundColor(.gray)
                                Text(dataManager.currentFlowerName)
                                    .font(.headline)
                                Text("₹\(dataManager.currentFlowerPrice)/kg")
                                    .foregroundColor(.green)
                            }
                        }
                    }

                    // MARK: Stock & Contact
                    cardView {
                        VStack(alignment: .leading, spacing: 16) {

                            Text("Stock & Contact")
                                .font(.headline)

                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Stock Status")
                                        .font(.subheadline)
                                        .fontWeight(.medium)

                                    Text("Is this flower currently available?")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }

                                Spacer()

                                Toggle("", isOn: $isInStock)
                                    .labelsHidden()
                                    .tint(.green)
                            }

                            TextField("Contact Phone Number", text: $phoneNumber)
                                .keyboardType(.phonePad)
                                .padding()
                                .background(Color.white)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.gray.opacity(0.3))
                                )
                        }
                    }

                    // MARK: Photos & Video
                    cardView {
                        VStack(alignment: .leading, spacing: 16) {

                            Text("Photos & Video")
                                .font(.headline)

                            // IMAGE PICKER
                            PhotosPicker(
                                selection: $selectedImages,
                                maxSelectionCount: 3,
                                matching: .images
                            ) {
                                uploadBox(
                                    icon: "photo.on.rectangle",
                                    title: "Select Photos",
                                    subtitle: "Up to 3 photos"
                                )
                            }
                            .onChange(of: selectedImages) { _, _ in
                                loadImages()
                            }
                            if !imagePreviews.isEmpty {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(imagePreviews.indices, id: \.self) { index in
                                            Image(uiImage: imagePreviews[index])
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 80, height: 80)
                                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                        }
                                    }
                                }
                            }

                            // VIDEO PICKER
                            PhotosPicker(
                                selection: $selectedVideo,
                                matching: .videos
                            ) {
                                uploadBox(
                                    icon: "video",
                                    title: "Select Video",
                                    subtitle: "1 video only"
                                )
                            }
                            .onChange(of: selectedVideo) { _, _ in
                                loadVideo()
                            }

                            // VIDEO PREVIEW
                            if let videoURL {
                                VideoPlayer(player: AVPlayer(url: videoURL))
                                    .frame(height: 180)
                                    .cornerRadius(12)
                            }
                        }
                    }

                    Spacer(minLength: 80)
                }
                .padding(.top)
            }

            // MARK: Bottom Buttons
            HStack(spacing: 16) {

                Button {
                    saveDraft()
                } label: {
                    Text("Save Draft")
                        .font(.headline)
                        .foregroundColor(.green)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.green, lineWidth: 2)
                        )
                }

                Button {
                    publishListing()
                } label: {
                    if viewModel.isLoading {
                        ProgressView().tint(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                    } else {
                        Text("Publish\nListing")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                    }
                }
                .background(Color.green)
                .cornerRadius(14)
                .disabled(viewModel.isLoading)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .alert("🎉 Published Successfully!", isPresented: $showSuccessAlert) {
            Button("View My Listings") {
                // Notify data manager to refresh views
                dataManager.notifyPublishComplete()
                // Navigate to growerhome
                path.removeLast(path.count)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    path.append(AppRoute.growerhome)
                }
            }
            Button("View All Flowers") {
                // Notify data manager to refresh views
                dataManager.notifyPublishComplete()
                // Navigate to homeview
                path.removeLast(path.count)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    path.append(AppRoute.homeview)
                }
            }
        } message: {
            Text("Your flower '\(dataManager.currentFlowerName)' is now live! It will appear in your listings and the home feed.")
        }
        .alert("Error", isPresented: $showErrorAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: Save Draft
    func saveDraft() {
        let flowerId = dataManager.currentFlowerId
        
        viewModel.submitStock(
            flowerId: flowerId,
            stockStatus: isInStock,
            contactPhone: phoneNumber,
            action: "draft"
        ) { success, message in
            if success {
                alertMessage = "Draft saved!"
                showSuccessAlert = true
            } else {
                alertMessage = message
                showErrorAlert = true
            }
        }
    }
    
    // MARK: Publish Listing
    func publishListing() {
        guard !phoneNumber.isEmpty else {
            alertMessage = "Please enter contact phone number"
            showErrorAlert = true
            return
        }
        
        guard !imagePreviews.isEmpty else {
            alertMessage = "Please select at least one photo"
            showErrorAlert = true
            return
        }
        
        let flowerId = dataManager.currentFlowerId
        print("📤 Publishing flower ID: \(flowerId) with \(imagePreviews.count) images")
        
        // Use new function with images
        viewModel.submitStockWithImages(
            flowerId: flowerId,
            stockStatus: isInStock,
            contactPhone: phoneNumber,
            action: "publish",
            images: imagePreviews
        ) { success, message in
            if success {
                showSuccessAlert = true
            } else {
                alertMessage = message
                showErrorAlert = true
            }
        }
    }

    // MARK: Card Wrapper
    func cardView<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding()
            .background(Color.white)
            .cornerRadius(18)
            .shadow(color: .black.opacity(0.05), radius: 8)
            .padding(.horizontal)
    }

    // MARK: Upload Box UI
    func uploadBox(icon: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.gray)
                .padding(12)
                .background(Color.gray.opacity(0.1))
                .clipShape(Circle())

            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)

            Text(subtitle)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .stroke(style: StrokeStyle(lineWidth: 1, dash: [6]))
                .foregroundColor(Color.gray.opacity(0.4))
        )
    }

    // MARK: Load Images
    func loadImages() {
        imagePreviews.removeAll()

        for item in selectedImages {
            Task {
                if let data = try? await item.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    await MainActor.run {
                        imagePreviews.append(uiImage)
                    }
                }
            }
        }
    }

    // MARK: Load Video
    func loadVideo() {
        Task {
            if let item = selectedVideo,
               let url = try? await item.loadTransferable(type: URL.self) {
                await MainActor.run {
                    videoURL = url
                }
            }
        }
    }
}
