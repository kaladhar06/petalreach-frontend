import SwiftUI

struct SaveAddressView: View {
    
    @Binding var path: NavigationPath
    
    @State private var fullName = ""
    @State private var phoneNumber = ""
    @State private var streetAddress = ""
    @State private var city = ""
    @State private var pincode = ""
    @State private var selectedAddressType = "HOME"
    
    @StateObject private var viewModel = SaveAddressViewModel()
    @AppStorage("userId") var userId: Int = 0
    
    let addressTypes = ["HOME", "WORK", "OTHER"]
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color(.systemBackground), Color(.systemGroupedBackground)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    
                    // Header Card
                    headerCard
                    
                    // Address Form Card
                    addressFormCard
                    
                    // Address Type Selection
                    addressTypeSelector
                    
                    // Saved Addresses List
                    if !viewModel.savedAddresses.isEmpty {
                        savedAddressesList
                    }
                    
                    Spacer(minLength: 20)
                    
                    // Save Button
                    saveButton
                }
                .padding()
            }
        }
        .navigationTitle("Save Address")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.fetchSavedAddresses(userId: userId) { _, _ in }
        }
        .alert(
            viewModel.alertTitle,
            isPresented: $viewModel.showAlert,
            actions: {
                Button("OK", role: .cancel) {}
            },
            message: {
                Text(viewModel.errorMessage ?? viewModel.successMessage ?? "")
            }
        )
    }
    
    // MARK: - Header Card
    private var headerCard: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.green.opacity(0.3), Color.green.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                
                Image(systemName: "mappin.and.ellipse")
                    .font(.title)
                    .foregroundColor(.green)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Add New Address")
                    .font(.headline)
                    .fontWeight(.bold)
                
                Text("Save your delivery address")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Address Form Card
    private var addressFormCard: some View {
        VStack(spacing: 16) {
            
            // Full Name
            VStack(alignment: .leading, spacing: 8) {
                Label("Full Name", systemImage: "person.fill")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                TextField("Enter your full name", text: $fullName)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
            }
            
            // Phone Number
            VStack(alignment: .leading, spacing: 8) {
                Label("Phone Number", systemImage: "phone.fill")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                TextField("Enter phone number", text: $phoneNumber)
                    .keyboardType(.phonePad)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
            }
            
            // Street Address
            VStack(alignment: .leading, spacing: 8) {
                Label("Street Address", systemImage: "house.fill")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                TextField("Enter street address", text: $streetAddress)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
            }
            
            // City and Pincode
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 8) {
                    Label("City", systemImage: "building.2.fill")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    TextField("City", text: $city)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Label("Pincode", systemImage: "number")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    TextField("Pincode", text: $pincode)
                        .keyboardType(.numberPad)
                        .padding()
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(12)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Address Type Selector
    private var addressTypeSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Address Type")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
            
            HStack(spacing: 12) {
                ForEach(addressTypes, id: \.self) { type in
                    Button {
                        withAnimation(.spring(response: 0.3)) {
                            selectedAddressType = type
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: iconForType(type))
                                .font(.callout)
                            Text(type)
                                .font(.callout)
                                .fontWeight(.medium)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(selectedAddressType == type ? Color.green : Color(.secondarySystemBackground))
                        )
                        .foregroundColor(selectedAddressType == type ? .white : .primary)
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Saved Addresses List
    private var savedAddressesList: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Saved Addresses")
                    .font(.headline)
                    .fontWeight(.bold)
                
                Spacer()
                
                Text("\(viewModel.savedAddresses.count)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.green)
                    .cornerRadius(12)
            }
            
            ForEach(viewModel.savedAddresses) { address in
                SavedAddressCard(address: address) {
                    viewModel.deleteAddress(addressId: address.id) { success, _ in
                        if success {
                            // Address removed from list automatically in viewModel
                        }
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }
    
    // MARK: - Save Button
    private var saveButton: some View {
        Button {
            guard !fullName.isEmpty,
                  !phoneNumber.isEmpty,
                  !streetAddress.isEmpty,
                  !city.isEmpty,
                  !pincode.isEmpty else {
                viewModel.alertTitle = "Error"
                viewModel.errorMessage = "Please fill all fields"
                viewModel.showAlert = true
                return
            }
            
            viewModel.saveAddress(
                userId: userId,
                fullName: fullName,
                phone: phoneNumber,
                street: streetAddress,
                city: city,
                pincode: pincode
            ) { success, _ in
                if success {
                    // Clear form
                    fullName = ""
                    phoneNumber = ""
                    streetAddress = ""
                    city = ""
                    pincode = ""
                    
                    // Refresh saved addresses
                    viewModel.fetchSavedAddresses(userId: userId) { _, _ in }
                }
            }
        } label: {
            HStack(spacing: 12) {
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title3)
                }
                
                Text(viewModel.isLoading ? "Saving..." : "Save Address")
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: [Color.green, Color.green.opacity(0.8)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(16)
            .shadow(color: .green.opacity(0.3), radius: 10, x: 0, y: 5)
        }
        .disabled(viewModel.isLoading)
    }
    
    // MARK: - Helper Functions
    private func iconForType(_ type: String) -> String {
        switch type {
        case "HOME":
            return "house.fill"
        case "WORK":
            return "briefcase.fill"
        case "OTHER":
            return "mappin.circle.fill"
        default:
            return "location.fill"
        }
    }
}

// MARK: - Saved Address Card
struct SavedAddressCard: View {
    let address: UserAddress
    let onDelete: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color.green.opacity(0.1))
                    .frame(width: 44, height: 44)
                
                Image(systemName: "mappin.circle.fill")
                    .font(.title2)
                    .foregroundColor(.green)
            }
            
            // Address Details
            VStack(alignment: .leading, spacing: 4) {
                Text(address.fullName)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(address.phone)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("\(address.street), \(address.city) - \(address.pincode)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                // Order Status Badge
                if address.orderStatus != "Pending" {
                    Text(address.orderStatus)
                        .font(.caption2)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(statusColor(for: address.orderStatus))
                        .cornerRadius(8)
                        .padding(.top, 4)
                }
            }
            
            Spacer()
            
            // Delete Button
            Button {
                onDelete()
            } label: {
                Image(systemName: "trash.fill")
                    .font(.callout)
                    .foregroundColor(.red.opacity(0.7))
                    .padding(8)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    private func statusColor(for status: String) -> Color {
        switch status.lowercased() {
        case "placed":
            return Color.blue
        case "delivered":
            return Color.green
        case "cancelled":
            return Color.red
        default:
            return Color.gray
        }
    }
}

#Preview {
    NavigationStack {
        SaveAddressView(path: .constant(NavigationPath()))
    }
}
