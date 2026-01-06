import SwiftUI

struct CheckoutAddressView: View {

    @Binding var path: NavigationPath

    @State private var fullName = ""
    @State private var phoneNumber = ""
    @State private var streetAddress = ""
    @State private var city = ""
    @State private var pincode = ""

    @StateObject private var viewModel = AddressViewModel()
    @AppStorage("userId") var userId: Int = 0

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 20) {

                VStack(spacing: 16) {

                    CustomTextField(
                        placeholder: "Full Name",
                        text: $fullName
                    )

                    CustomTextField(
                        placeholder: "Phone Number",
                        text: $phoneNumber,
                        keyboard: .phonePad
                    )

                    CustomTextField(
                        placeholder: "Street Address",
                        text: $streetAddress
                    )

                    HStack {
                        CustomTextField(
                            placeholder: "City",
                            text: $city
                        )

                        CustomTextField(
                            placeholder: "Pincode",
                            text: $pincode,
                            keyboard: .numberPad
                        )
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(16)

                Spacer()

                Button {
                    guard !fullName.isEmpty,
                          !phoneNumber.isEmpty,
                          !streetAddress.isEmpty,
                          !city.isEmpty,
                          !pincode.isEmpty else {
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
                            // Go back to address list after saving
                            path.removeLast()
                        }
                    }
                } label: {
                    Text(viewModel.isLoading ? "Saving..." : "Save Address")
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(12)
                }
                .disabled(viewModel.isLoading)
            }
            .padding()
        }
        .alert(
            "Error",
            isPresented: $viewModel.showAlert,
            actions: {
                Button("OK", role: .cancel) {}
            },
            message: {
                Text(viewModel.errorMessage ?? "")
            }
        )
    }
}
