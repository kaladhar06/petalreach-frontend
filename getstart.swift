import SwiftUI

struct getstartView: View {
    @Binding var path: NavigationPath
    var body: some View {
        ZStack {
            // Full-screen green background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.23, green: 0.55, blue: 0.18),
                    Color(red: 0.18, green: 0.48, blue: 0.15)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack {
                Spacer()

                // Logo + App Name (CENTER)
                VStack(spacing: 24) {
                    Image("petal_flower")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 160, height: 160)

                    VStack(spacing: 6) {
                        Text("petal")
                        Text("reach")
                    }
                    .font(.custom("Georgia", size: 52))
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                }

                Spacer()

                // Get Started Button (BOTTOM)
                Button(action: {
                    path.append(AppRoute.selection)
                    // Navigate to next screen
                }) {
                    Text("Get Started")
                        .font(.headline)
                        .foregroundColor(.green)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(14)
                        .padding(.horizontal, 32)
                }
                .padding(.bottom, 40)
            }
        }
    }
}


