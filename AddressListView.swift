import SwiftUI

// MARK: - Address Model
struct SavedAddress: Codable, Identifiable {
    let id: Int
    let user_id: Int
    let full_name: String
    let phone: String
    let street: String
    let city: String
    let pincode: String
    let address_type: String?
    let is_default: Int?
    let created_at: String
    
    var fullAddress: String {
        "\(street), \(city) \(pincode)"
    }
    
    var displayAddressType: String {
        address_type ?? "HOME"
    }
    
    var isDefaultAddress: Int {
        is_default ?? 0
    }
}

struct AddressListResponse: Codable {
    let success: Bool
    let addresses: [SavedAddress]?
    let message: String?
}

// MARK: - Address List View
struct AddressListView: View {
    @Binding var path: NavigationPath
    @StateObject private var viewModel = AddressListViewModel()
    
    // TODO: Replace with actual user ID
    private let userId: Int = 1
    
    @State private var showDeleteAlert = false
    @State private var addressToDelete: SavedAddress?
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 20) {
                // Header
                Text("ADDRESS")
                    .font(.system(size: 18, weight: .bold))
                    .padding(.horizontal)
                    .padding(.top)
                
                // Add New Address Button
                Button {
                    path.append(AppRoute.address)
                } label: {
                    HStack {
                        Image(systemName: "plus")
                        Text("ADD NEW ADDRESS")
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.blue)
                }
                .padding(.horizontal)
                
                if viewModel.isLoading {
                    Spacer()
                    ProgressView("Loading addresses...")
                    Spacer()
                } else if viewModel.addresses.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "mappin.slash")
                            .font(.system(size: 50))
                            .foregroundColor(.gray.opacity(0.5))
                        Text("No saved addresses")
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity)
                    Spacer()
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            // Default Address Section
                            if let defaultAddr = viewModel.addresses.first(where: { $0.isDefaultAddress == 1 }) {
                                Text("DEFAULT ADDRESS")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.gray)
                                    .padding(.horizontal)
                                
                                addressCard(address: defaultAddr)
                            }
                            
                            // Other Addresses
                            let otherAddresses = viewModel.addresses.filter { $0.isDefaultAddress != 1 }
                            if !otherAddresses.isEmpty {
                                Text("OTHER ADDRESSES")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.gray)
                                    .padding(.horizontal)
                                    .padding(.top, 10)
                                
                                ForEach(otherAddresses) { addr in
                                    addressCard(address: addr)
                                }
                            }
                        }
                        .padding(.bottom, 20)
                    }
                }
                
                Spacer()
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    path.removeLast()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                    .foregroundColor(.blue)
                }
            }
        }
        .alert("Remove Address", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) {
                addressToDelete = nil
            }
            Button("Remove", role: .destructive) {
                if let addr = addressToDelete {
                    viewModel.deleteAddress(addressId: addr.id) {
                        viewModel.fetchAddresses(userId: userId)
                    }
                }
                addressToDelete = nil
            }
        } message: {
            Text("Are you sure you want to remove this address?")
        }
        .onAppear {
            viewModel.fetchAddresses(userId: userId)
        }
    }
    
    // MARK: - Address Card
    func addressCard(address: SavedAddress) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(address.full_name)
                        .font(.system(size: 16, weight: .semibold))
                    
                    Text(address.fullAddress)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    Text(address.phone)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                // Address Type Badge
                Text(address.displayAddressType)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.gray.opacity(0.15))
                    .cornerRadius(4)
            }
            
            Divider()
            
            // Edit & Remove Buttons
            HStack {
                Button {
                    // TODO: Edit address
                } label: {
                    Text("EDIT")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.blue)
                }
                .frame(maxWidth: .infinity)
                
                Divider()
                    .frame(height: 20)
                
                Button {
                    addressToDelete = address
                    showDeleteAlert = true
                } label: {
                    Text("REMOVE")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.blue)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 5)
        .padding(.horizontal)
    }
}

// MARK: - Address List ViewModel
class AddressListViewModel: ObservableObject {
    @Published var addresses: [SavedAddress] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    func fetchAddresses(userId: Int) {
        guard let url = URL(string: "\(ServiceApi.address)?user_id=\(userId)") else {
            return
        }
        
        isLoading = true
        
        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                
                guard let data = data else { return }
                
                do {
                    let response = try JSONDecoder().decode(AddressListResponse.self, from: data)
                    if response.success, let addresses = response.addresses {
                        self?.addresses = addresses
                    }
                } catch {
                    print("Decode error: \(error)")
                }
            }
        }.resume()
    }
    
    func deleteAddress(addressId: Int, completion: @escaping () -> Void) {
        // Use URL query parameter with delete=1
        guard let url = URL(string: "\(ServiceApi.address)?address_id=\(addressId)&delete=1") else {
            return
        }
        
        print("🗑️ Deleting address: \(url)")
        
        URLSession.shared.dataTask(with: url) { data, _, error in
            if let data = data, let response = String(data: data, encoding: .utf8) {
                print("🗑️ Delete response: \(response)")
            }
            DispatchQueue.main.async {
                completion()
            }
        }.resume()
    }
}
