import SwiftUI
import PhotosUI

struct AddFlowerResponse: Codable {
    let status: Bool
    let message: String
    let flower_id: Int?
}

struct AddNewFlowerView: View {
    @Binding var path: NavigationPath

    // MARK: - State
    @State private var flowerName = ""
    @State private var quantityKg = ""
    @State private var pricePerKg = ""
    @State private var stateName = ""
    @State private var districtName = ""
    @State private var villageName = ""
    @State private var contactPhone = ""
    @State private var stockStatus = true

    // Photo & Video Selection
    @State private var selectedPhotoItems: [PhotosPickerItem] = []
    @State private var selectedImages: [UIImage] = []
    @State private var selectedVideoItem: PhotosPickerItem?
    @State private var selectedVideoData: Data?

    @State private var isLoading = false
    @State private var showErrorAlert = false
    @State private var alertMessage = ""
    
    @StateObject var viewModel = AddFlowerViewModel()
    
    private let growerId: Int = 3

    var body: some View {
        VStack {
            ScrollView {
                VStack(spacing: 24) {

                    // Back Button
                    HStack {
                        Button {
                            path.removeLast()
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                Text("Back")
                            }
                            .foregroundColor(.blue)
                        }
                        Spacer()
                    }
                    .padding(.horizontal)

                    Text("Add New Flower")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)

                    // Basic Information
                    cardView {
                        VStack(spacing: 16) {
                            sectionTitle("Basic Information")
                            inputField("Flower Name", text: $flowerName)
                            inputField("Available Quantity (KG)", text: $quantityKg)
                                .keyboardType(.decimalPad)
                        }
                    }

                    // Pricing
                    cardView {
                        VStack(spacing: 16) {
                            sectionTitle("Pricing")
                            inputField("Price per 1 KG (₹)", text: $pricePerKg)
                                .keyboardType(.numberPad)
                        }
                    }

                    // Location
                    cardView {
                        VStack(spacing: 16) {
                            sectionTitle("Location")
                            inputField("State", text: $stateName)
                            inputField("District", text: $districtName)
                            inputField("Village / Area", text: $villageName)
                        }
                    }

                    // Stock Status
                    cardView {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Stock Status")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                Text("Is this flower currently available?")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                            Spacer()
                            Toggle("", isOn: $stockStatus)
                                .tint(.green)
                        }
                    }

                    // Contact Phone
                    cardView {
                        VStack(spacing: 16) {
                            inputField("Contact Phone Number", text: $contactPhone)
                                .keyboardType(.phonePad)
                        }
                    }

                    // MARK: - Photos & Video Section
                    cardView {
                        VStack(alignment: .leading, spacing: 16) {
                            sectionTitle("Photos & Video")

                            // Select Photos
                            PhotosPicker(
                                selection: $selectedPhotoItems,
                                maxSelectionCount: 3,
                                matching: .images
                            ) {
                                VStack(spacing: 8) {
                                    Image(systemName: "photo.on.rectangle.angled")
                                        .font(.system(size: 32))
                                        .foregroundColor(.blue)
                                    Text("Select Photos")
                                        .font(.subheadline)
                                        .foregroundColor(.blue)
                                    Text("Up to 3 photos")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 24)
                                .background(Color.gray.opacity(0.08))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(style: StrokeStyle(lineWidth: 1, dash: [5]))
                                        .foregroundColor(.gray.opacity(0.4))
                                )
                            }

                            // Show selected images
                            if !selectedImages.isEmpty {
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(selectedImages.indices, id: \.self) { index in
                                            ZStack(alignment: .topTrailing) {
                                                Image(uiImage: selectedImages[index])
                                                    .resizable()
                                                    .scaledToFill()
                                                    .frame(width: 80, height: 80)
                                                    .cornerRadius(10)
                                                    .clipped()

                                                Button {
                                                    selectedImages.remove(at: index)
                                                    if index < selectedPhotoItems.count {
                                                        selectedPhotoItems.remove(at: index)
                                                    }
                                                } label: {
                                                    Image(systemName: "xmark.circle.fill")
                                                        .foregroundColor(.red)
                                                        .background(Color.white.clipShape(Circle()))
                                                }
                                                .offset(x: 6, y: -6)
                                            }
                                        }
                                    }
                                }
                            }

                            // Select Video
                            PhotosPicker(
                                selection: $selectedVideoItem,
                                matching: .videos
                            ) {
                                VStack(spacing: 8) {
                                    Image(systemName: "video.fill")
                                        .font(.system(size: 32))
                                        .foregroundColor(.blue)
                                    Text("Select Video")
                                        .font(.subheadline)
                                        .foregroundColor(.blue)
                                    Text("1 video only")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 24)
                                .background(Color.gray.opacity(0.08))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(style: StrokeStyle(lineWidth: 1, dash: [5]))
                                        .foregroundColor(.gray.opacity(0.4))
                                )
                            }

                            // Show video selected indicator
                            if selectedVideoData != nil {
                                HStack {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                    Text("Video selected")
                                        .font(.caption)
                                        .foregroundColor(.green)
                                    Spacer()
                                    Button {
                                        selectedVideoItem = nil
                                        selectedVideoData = nil
                                    } label: {
                                        Text("Remove")
                                            .font(.caption)
                                            .foregroundColor(.red)
                                    }
                                }
                                .padding(8)
                                .background(Color.green.opacity(0.1))
                                .cornerRadius(8)
                            }
                        }
                    }
                }
                .padding(.top)
            }

            // Bottom Buttons
            HStack(spacing: 16) {
                Button {
                    // Save Draft action
                } label: {
                    Text("Save Draft")
                        .font(.headline)
                        .foregroundColor(.green)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.green, lineWidth: 2)
                        )
                        .cornerRadius(14)
                }

                Button {
                    publishFlower()
                } label: {
                    if isLoading {
                        ProgressView().tint(.white)
                    } else {
                        Text("Publish\nListing")
                            .font(.headline)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green)
                .cornerRadius(14)
                .disabled(isLoading)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarHidden(true)
        .alert("Error", isPresented: $showErrorAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
        .onChange(of: selectedPhotoItems) { newItems in
            loadSelectedPhotos(from: newItems)
        }
        .onChange(of: selectedVideoItem) { newItem in
            loadSelectedVideo(from: newItem)
        }
    }

    // MARK: - Load Photos
    private func loadSelectedPhotos(from items: [PhotosPickerItem]) {
        selectedImages = []
        for item in items {
            item.loadTransferable(type: Data.self) { result in
                DispatchQueue.main.async {
                    if case .success(let data) = result, let data = data,
                       let image = UIImage(data: data) {
                        selectedImages.append(image)
                    }
                }
            }
        }
    }

    // MARK: - Load Video
    private func loadSelectedVideo(from item: PhotosPickerItem?) {
        guard let item = item else {
            selectedVideoData = nil
            return
        }
        item.loadTransferable(type: Data.self) { result in
            DispatchQueue.main.async {
                if case .success(let data) = result {
                    selectedVideoData = data
                }
            }
        }
    }

    // MARK: - Publish Flower
    private func publishFlower() {
        guard !flowerName.isEmpty, !quantityKg.isEmpty, !pricePerKg.isEmpty else {
            alertMessage = "Please fill in all required fields"
            showErrorAlert = true
            return
        }

        isLoading = true
        viewModel.addFlowerWithMedia(
            growerId: growerId,
            flowerName: flowerName,
            quantityKg: quantityKg,
            pricePerKg: pricePerKg,
            state: stateName,
            district: districtName,
            village: villageName,
            contactPhone: contactPhone,
            stockStatus: stockStatus ? 1 : 0,
            image: selectedImages.last,
            videoData: selectedVideoData
        ) { success, message, flowerId in
            isLoading = false
            if success {
                print("✅ Flower published with ID: \(flowerId)")
                FlowerDataManager.shared.shouldRefreshGrowerHome = true
                path.removeLast()
            } else {
                alertMessage = message
                showErrorAlert = true
            }
        }
    }

    // MARK: - UI Helpers
    func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.subheadline)
            .fontWeight(.semibold)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    func cardView<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding()
            .background(Color.white)
            .cornerRadius(18)
            .shadow(color: .black.opacity(0.05), radius: 8)
            .padding(.horizontal)
    }

    func inputField(_ placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .padding()
            .background(Color.white)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gray.opacity(0.3))
            )
    }
}
