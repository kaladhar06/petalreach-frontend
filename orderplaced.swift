import SwiftUI

struct OrderSuccessView: View {
    @Binding var path: NavigationPath
    var body: some View {
        ZStack {
            
            // Background
            Color(red: 0.07, green: 0.55, blue: 0.38)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                
                Spacer()
                
                // Check Icon
                Image(systemName: "checkmark")
                    .font(.title)
                    .foregroundColor(.white)
                    .padding(18)
                    .background(
                        Circle()
                            .stroke(Color.white, lineWidth: 2)
                    )
                
                // Title
                Text("Order placed Successfully")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                // Subtitle
                Text("your order #12345 has been confirmed")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
                
                Spacer()
                
                // Back to Home Button
                Button(action: {
                    path.append(AppRoute.homeview)
                    // Navigate back to home
                }) {
                    Text("Back to home")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(red: 0.05, green: 0.42, blue: 0.30))
                        .cornerRadius(14)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }
        }
    }
}
