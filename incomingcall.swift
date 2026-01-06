//
//  incomingcall.swift
//  PetalReach
//
//  Created by SAIL on 18/12/25.
//

import SwiftUI

struct IncomingCallView: View {
    @Binding var path: NavigationPath
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.55, green: 0.60, blue: 0.50),
                    Color(red: 0.68, green: 0.72, blue: 0.62)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 24) {
                
                Spacer(minLength: 40)
                
                // Avatar
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.8), lineWidth: 3)
                        .frame(width: 140, height: 140)
                    
                    Circle()
                        .fill(Color.white)
                        .frame(width: 80, height: 80)
                        .shadow(radius: 8)
                    
                    VStack {
                        Text("J")
                        Text("D")
                    }
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundColor(.gray)
                }
                
                // Name & Details
                VStack(spacing: 6) {
                    Text("Ramesh Kumar")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Text("+91 98765 43210")
                        .font(.system(size: 15))
                        .foregroundColor(.white.opacity(0.85))
                    
                    Text("Delivery Partner")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.7))
                }
                
                // Ringing pill
                Text("Ringing...")
                    .font(.system(size: 14))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .fill(Color.white.opacity(0.2))
                    )
                    .foregroundColor(.white)
                
                Spacer()
                
                // Control buttons
                HStack(spacing: 40) {
                    CallIconButton(systemName: "mic.fill")
                    CallIconButton(systemName: "speaker.wave.2.fill")
                }
                
                // End call button
                Button(action: {
                    path.removeLast()
                    // End call action
                }) {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 70, height: 70)
                        .overlay(
                            Image(systemName: "phone.down.fill")
                                .foregroundColor(.white)
                                .font(.system(size: 28))
                        )
                        .shadow(radius: 10)
                }
                .padding(.top, 10)
                
                Spacer(minLength: 30)
            }
            .padding()
        }
    }
}

struct CallIconButton: View {
    let systemName: String
    
    var body: some View {
        Button(action: {
            // Button action
        }) {
            Circle()
                .fill(Color.white.opacity(0.25))
                .frame(width: 56, height: 56)
                .overlay(
                    Image(systemName: systemName)
                        .foregroundColor(.white)
                        .font(.system(size: 20))
                )
        }
    }
}
