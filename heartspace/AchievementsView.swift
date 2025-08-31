//
//  AchievementsView.swift
//  heartspace
//
//  Created by Jacob on 30/08/2025.
//

import SwiftUI

struct AchievementsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var dataManager: DataManager
    
    private let achievementColors: [Color] = [
        Color.blue, Color.green, Color.orange, Color.purple, 
        Color.red, Color.pink, Color.yellow
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.969, green: 0.796, blue: 0.698), // #F7CBB2
                        Color(red: 0.831, green: 0.937, blue: 0.910)  // #D4EFE8
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Current Streak Summary
                        VStack(spacing: 16) {
                            Text("Current Streak")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                            
                            Text("\(dataManager.getNoContactDays())")
                                .font(.system(size: 48, weight: .bold))
                                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                            
                            Text("Days")
                                .font(.title3)
                                .foregroundColor(.gray)
                        }
                        .padding(24)
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(radius: 2)
                        
                        // Achievements List
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Achievements")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                            
                            LazyVStack(spacing: 16) {
                                ForEach(Array(dataManager.milestones.enumerated()), id: \.element.objectID) { index, milestone in
                                    AchievementRowView(
                                        milestone: milestone,
                                        currentDays: dataManager.getNoContactDays(),
                                        color: achievementColors[index % achievementColors.count]
                                    )
                                }
                            }
                        }
                        .padding(24)
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(radius: 2)
                    }
                    .padding(16)
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("Achievements")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color("AccentColor"))
                }
            }
        }
    }
}



struct AchievementRowView: View {
    let milestone: Milestone
    let currentDays: Int
    let color: Color
    
    var isUnlocked: Bool {
        milestone.isUnlocked
    }
    
    var description: String {
        "\(milestone.daysRequired) days of no contact"
    }
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: milestone.icon ?? "star.fill")
                .font(.title2)
                .foregroundColor(isUnlocked ? color : .gray.opacity(0.5))
                .frame(width: 40, height: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(milestone.title ?? "Unknown")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(isUnlocked ? Color(red: 0.122, green: 0.227, blue: 0.278) : .gray)
                
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            if isUnlocked {
                VStack(alignment: .trailing, spacing: 2) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.green)
                    
                    if let unlockDate = milestone.unlockDate {
                        Text(unlockDate, style: .date)
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
            } else {
                Text("\(Int(milestone.daysRequired) - currentDays) days left")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.trailing)
            }
        }
        .padding(16)
        .background(isUnlocked ? color.opacity(0.1) : Color.gray.opacity(0.05))
        .cornerRadius(16)
    }
}
