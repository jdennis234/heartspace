//
//  SettingsView.swift
//  heartspace
//
//  Created by Jacob on 30/08/2025.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var dataManager: DataManager
    @State private var nickname: String = ""
    @State private var breakupDate = Date()
    @State private var showResetAlert = false
    @State private var notificationsEnabled: Bool = true
    @State private var dailyPledgeReminderEnabled: Bool = true
    @State private var reminderTime = Date()
    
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
                        // Profile Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Profile")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                            
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Nickname (Optional)")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(.gray)
                                
                                TextField("Enter nickname", text: $nickname)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .onAppear {
                                        nickname = dataManager.profile?.nickname ?? ""
                                    }
                            }
                            
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Breakup Date")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(.gray)
                                
                                DatePicker("", selection: $breakupDate, displayedComponents: .date)
                                    .datePickerStyle(CompactDatePickerStyle())
                                    .onAppear {
                                        breakupDate = dataManager.profile?.breakupDate ?? Date()
                                    }
                            }
                        }
                        .padding(24)
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(radius: 2)
                        
                        // No Contact Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("No Contact")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                            
                            if let noContact = dataManager.noContact {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Text("Current Streak:")
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                        Spacer()
                                        Text("\(noContact.currentStreakDays) days")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                                    }
                                    
                                    HStack {
                                        Text("Total Resets:")
                                            .font(.subheadline)
                                            .foregroundColor(.gray)
                                        Spacer()
                                        Text("\(noContact.totalResets)")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                                    }
                                    
                                    if let startDate = noContact.startDate {
                                        HStack {
                                            Text("Started:")
                                                .font(.subheadline)
                                                .foregroundColor(.gray)
                                            Spacer()
                                            Text(startDate, style: .date)
                                                .font(.subheadline)
                                                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                                        }
                                    }
                                }
                            }
                            
                            Button("Reset No Contact") {
                                showResetAlert = true
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(Color.red)
                            .cornerRadius(20)
                        }
                        .padding(24)
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(radius: 2)
                        
                        // Daily Pledge Settings Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Daily Pledge Settings")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                            
                            VStack(alignment: .leading, spacing: 12) {
                                Toggle("Enable Notifications", isOn: $notificationsEnabled)
                                    .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                                    .onAppear {
                                        notificationsEnabled = dataManager.appSettings?.notificationsEnabled ?? true
                                    }
                                
                                if notificationsEnabled {
                                    Toggle("Daily Pledge Reminders", isOn: $dailyPledgeReminderEnabled)
                                        .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                                        .onAppear {
                                            dailyPledgeReminderEnabled = dataManager.appSettings?.dailyPledgeReminderEnabled ?? true
                                        }
                                    
                                    if dailyPledgeReminderEnabled {
                                        VStack(alignment: .leading, spacing: 8) {
                                            Text("Reminder Time")
                                                .font(.subheadline)
                                                .fontWeight(.medium)
                                                .foregroundColor(.gray)
                                            
                                            DatePicker("", selection: $reminderTime, displayedComponents: .hourAndMinute)
                                                .datePickerStyle(CompactDatePickerStyle())
                                                .onAppear {
                                                    reminderTime = dataManager.appSettings?.dailyPledgeReminderTime ?? Date()
                                                }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(24)
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(radius: 2)
                        
                        // Save Button
                        Button("Save Changes") {
                            dataManager.updateProfile(nickname: nickname.isEmpty ? nil : nickname, breakupDate: breakupDate)
                            dataManager.updateSettings(
                                notificationsEnabled: notificationsEnabled,
                                dailyPledgeReminderEnabled: dailyPledgeReminderEnabled,
                                reminderTime: reminderTime
                            )
                            dismiss()
                        }
                        .foregroundColor(.white)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color("AccentColor"))
                        .cornerRadius(20)
                        .shadow(radius: 4)
                    }
                    .padding(16)
                    .padding(.bottom, 100)
                }
            }
            .navigationTitle("Settings")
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
        .alert("Reset No Contact?", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                dataManager.resetNoContact()
            }
        } message: {
            Text("This will reset your current streak to 0 days. Are you sure?")
        }
    }
}
