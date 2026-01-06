import SwiftUI

struct LoginSelectionView: View {
    @Binding var path: NavigationPath
    var body: some View {
        ZStack {
            // Background
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            VStack {
                Spacer()
                
                // Card Container
                VStack(spacing: 32) {
                    
                    // Logo & Title
                    VStack(spacing: 12) {
                        Image(systemName: "leaf.circle.fill")
                            .resizable()
                            .frame(width: 60, height: 60)
                            .foregroundColor(.green)
                        
                        Text("Petal Reach")
                            .font(.title)
                            .fontWeight(.semibold)
                            .foregroundColor(.green)
                    }
                    
                    // Buttons
                    VStack(spacing: 20) {
                        Button(action: {
                            path.append(AppRoute.loginpage)
                        }) {
                            Text("User Login")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.green)
                                .cornerRadius(12)
                        }
                        
                        Button(action: {
                            path.append(AppRoute.loginview)
                        }) {
                            Text("Admin Login")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.green)
                                .cornerRadius(12)
                        }
                    }
                }
                .padding(32)
                .background(Color.white)
                .cornerRadius(24)
                .shadow(color: Color.black.opacity(0.1), radius: 12, x: 0, y: 6)
                .padding(.horizontal, 24)
                
                Spacer()
            }
        }
    }
}
