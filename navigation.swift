import SwiftUI


// MARK: - App Navigation Routes
enum AppRoute: Hashable {

    case loginpage
    case createaccount
    case homeview
    case growerhome
    case recentlyview
    case cartview
    case productdetail(FlowerList)
    case addflower
    case stock
    case orderjourney
    case profileview
    case address
    case addresslist  // New: for showing saved addresses
    case editprofile
    case incomingcall
    case orderplaced
    case Payment
    case settings
    case privacy
    case conditions
    case help
    case selection
    case loginview
    case growercreate
}

// MARK: - Main Navigation View
struct MainNavigationView: View {
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            getstartView(path: $path)
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                        
                    case .loginpage:
                        LoginPageView(path: $path)
                        
                    case .createaccount:
                        CreateAccountView(path: $path)
                        
                    case .homeview:
                        HomeView(path: $path)
                        
                    case .growerhome:
                        SellerDashboardView(path: $path)
                        
                    case .recentlyview:
                        RecentlyViewedView(path: $path)
                        
                    case .cartview:
                        CartView(path: $path)
                        
                    case .productdetail(let flower):
                        ProductDetailView(path: $path,flower: flower)
                        
                    case .addflower:
                        AddNewFlowerView(path: $path)
                        
                    case .stock:
                        StockAndMediaView(path: $path)
                        
                    case .orderjourney:
                        OrderJourneyView(path: $path)
                        
                    case .profileview:
                        ProfileView(path: $path)
                        
                    case .address:
                        CheckoutAddressView(path: $path)
                    case .addresslist:
                        AddressListView(path: $path)
                    case .editprofile:
                        EditProfileView(path: $path)
                    case .incomingcall:
                        IncomingCallView(path: $path)
                    case .orderplaced:
                        OrderSuccessView(path: $path)
                    case .Payment:
                        CheckoutPaymentView(path: $path)
                    case .settings:
                        SettingsView(path: $path)
                    case .privacy:
                        PrivacyPolicyView(path: $path)
                    case .conditions:
                        TermsOfServiceView(path: $path)
                    case .help:
                        HelpCenterView(path: $path)
                    case .selection:
                        LoginSelectionView(path: $path)
                    case .loginview:
                        GrowerLoginView(path: $path)
                    case .growercreate:
                        CreateGrowerView(path: $path)
                    }
                }
        }
    }
}
