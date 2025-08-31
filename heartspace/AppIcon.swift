//
//  AppIcon.swift
//  heartspace
//
//  Created by Jacob on 30/08/2025.
//

import SwiftUI

// This file contains the app icon design that can be exported as an image
// To create the actual app icon, you would:
// 1. Run this in the simulator
// 2. Take a screenshot
// 3. Use an icon generator tool to create the various sizes
// 4. Replace the existing AppIcon.appiconset contents

struct AppIconView: View {
    var body: some View {
        ZStack {
            // Background gradient - extend beyond bounds to ensure no white edges
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.969, green: 0.796, blue: 0.698), // #F7CBB2
                    Color(red: 0.831, green: 0.937, blue: 0.910)  // #D4EFE8
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(width: 1200, height: 1200) // Larger than container
            .offset(x: -88, y: -88) // Center the larger background
            
            // Main heart symbol
            Image(systemName: "heart.fill")
                .font(.system(size: 120, weight: .medium))
                .foregroundColor(Color(red: 0.647, green: 0.847, blue: 0.694)) // #A5D8B1
            
            // Small decorative elements positioned at edges
            VStack {
                HStack {
                    Circle()
                        .fill(Color(red: 0.749, green: 0.953, blue: 0.376).opacity(0.3)) // #BFF460
                        .frame(width: 20, height: 20)
                        .offset(x: 20, y: 20)
                    Spacer()
                    Circle()
                        .fill(Color(red: 0.123, green: 0.227, blue: 0.278).opacity(0.2)) // #1F3A47
                        .frame(width: 16, height: 16)
                        .offset(x: -20, y: 20)
                }
                Spacer()
                HStack {
                    Circle()
                        .fill(Color(red: 0.123, green: 0.227, blue: 0.278).opacity(0.2)) // #1F3A47
                        .frame(width: 16, height: 16)
                        .offset(x: 20, y: -20)
                    Spacer()
                    Circle()
                        .fill(Color(red: 0.749, green: 0.953, blue: 0.376).opacity(0.3)) // #BFF460
                        .frame(width: 20, height: 20)
                        .offset(x: -20, y: -20)
                }
            }
        }
        .frame(width: 1024, height: 1024)
        .clipShape(RoundedRectangle(cornerRadius: 240)) // iOS app icons are rounded
    }
}

// Preview for development
struct AppIconView_Previews: PreviewProvider {
    static var previews: some View {
        AppIconView()
            .frame(width: 200, height: 200)
            .clipShape(RoundedRectangle(cornerRadius: 40))
    }
}
