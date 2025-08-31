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
    
    private let achievements = [
        Achievement(title: "First Week", description: "7 days of no contact", daysRequired: 7, icon: "1.circle.fill", color: Color.blue),
        Achievement(title: "Two Weeks", description: "14 days of no contact", daysRequired: 14, icon: "2.circle.fill", color: Color.green),
        Achievement(title: "One Month", description: "30 days of no contact", daysRequired: 30, icon: "3.circle.fill", color: Color.orange),
        Achievement(title: "Two Months", description: "60 days of no contact", daysRequired: 60, icon: "4.circle.fill", color: Color.purple),
        Achievement(title: "Three Months", description: "90 days of no contact", daysRequired: 90, icon: "5.circle.fill", color: Color.red),
        Achievement(title: "Half Year", description: "180 days of no contact", daysRequired: 180, icon: "6.circle.fill", color: Color.pink),
        Achievement(title: "Full Year", description: "365 days of no contact", daysRequired: 365, icon: "star.fill", color: Color.yellow)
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
                                ForEach(achievements, id: \.title) { achievement in
                                    AchievementRowView(
                                        achievement: achievement,
                                        currentDays: dataManager.getNoContactDays()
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

struct Achievement {
    let title: String
    let description: String
    let daysRequired: Int
    let icon: String
    let color: Color
}

struct AchievementRowView: View {
    let achievement: Achievement
    let currentDays: Int
    
    var isUnlocked: Bool {
        currentDays >= achievement.daysRequired
    }
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: achievement.icon)
                .font(.title2)
                .foregroundColor(isUnlocked ? achievement.color : .gray.opacity(0.5))
                .frame(width: 40, height: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(achievement.title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(isUnlocked ? Color(red: 0.122, green: 0.227, blue: 0.278) : .gray)
                
                Text(achievement.description)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            if isUnlocked {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(.green)
            } else {
                Text("\(achievement.daysRequired - currentDays) days left")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.trailing)
            }
        }
        .padding(16)
        .background(isUnlocked ? achievement.color.opacity(0.1) : Color.gray.opacity(0.05))
        .cornerRadius(16)
    }
}
