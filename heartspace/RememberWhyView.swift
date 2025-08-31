//
//  RememberWhyView.swift
//  heartspace
//
//  Created by Jacob on 30/08/2025.
//

import SwiftUI

struct RememberWhyView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var dataManager: DataManager
    @State private var reasonText = ""
    @State private var showSavedToast = false
    @State private var showError = false
    
    var body: some View {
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
            
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 16) {
                    HStack {
                        Button(action: {
                            dismiss()
                        }) {
                            Image(systemName: "xmark")
                                .font(.title2)
                                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                                .frame(width: 36, height: 36)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        }
                        
                        Spacer()
                        
                        Text("Remember Why")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                        
                        Spacer()
                        
                        // Invisible button for spacing
                        Button(action: {}) {
                            Image(systemName: "xmark")
                                .font(.title2)
                                .foregroundColor(.clear)
                                .frame(width: 36, height: 36)
                        }
                        .disabled(true)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    
                    Text("Write down why you ended things. This will help you stay strong during difficult moments.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                .padding(.bottom, 24)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.969, green: 0.796, blue: 0.698), // #F7CBB2
                            Color(red: 0.831, green: 0.937, blue: 0.910)  // #D4EFE8
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                
                // Main Content
                ScrollView {
                    VStack(spacing: 24) {
                        // Icon and Title
                        VStack(spacing: 16) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 48))
                                .foregroundColor(.white)
                                .frame(width: 80, height: 80)
                                .background(Color(red: 0.957, green: 0.843, blue: 0.404)) // #F4D767
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                            
                            Text("Why I'm Moving On")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 32)
                        
                        // Text Input Area
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Your Reason")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                                .padding(.bottom, 4)
                            
                            ZStack(alignment: .topLeading) {
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.white)
                                    .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
                                
                                VStack(spacing: 0) {
                                    if reasonText.isEmpty {
                                        VStack(alignment: .leading, spacing: 8) {
                                            Text("Start writing your reasons here...")
                                                .foregroundColor(.gray.opacity(0.7))
                                                .font(.body)
                                                .padding(.top, 16)
                                                .padding(.horizontal, 16)
                                            
                                            Text("For example:")
                                                .foregroundColor(.gray.opacity(0.7))
                                                .font(.body)
                                                .padding(.horizontal, 16)
                                            
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text("• They never listened to me")
                                                Text("• We had different life goals")
                                                Text("• They didn't respect my boundaries")
                                            }
                                            .foregroundColor(.gray.opacity(0.7))
                                            .font(.body)
                                            .padding(.horizontal, 16)
                                        }
                                        Spacer()
                                    }
                                    
                                    TextEditor(text: $reasonText)
                                        .font(.body)
                                        .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                                        .background(Color.clear)
                                        .padding(16)
                                        .frame(minHeight: 200)
                                }
                            }
                            .frame(height: 280)
                        }
                        .padding(.bottom, 16)
                        
                        // Save Button
                        Button(action: {
                            saveReason()
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                
                                Text("Save My Reason")
                                    .font(.title3)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.647, green: 0.847, blue: 0.694), // #A5D8B1
                                        Color(red: 0.482, green: 0.820, blue: 0.800)  // #7BD1CC
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(16)
                            .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                        }
                        .disabled(reasonText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .opacity(reasonText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.6 : 1.0)
                        .padding(.top, 8)
                        
                        // Helpful Tips
                        VStack(alignment: .leading, spacing: 12) {
                            Text("💡 Helpful Tips")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                            
                            VStack(alignment: .leading, spacing: 8) {
                                TipRow(icon: "pencil", text: "Be honest and specific about what happened")
                                TipRow(icon: "heart", text: "Focus on behaviors, not attacking their character")
                                TipRow(icon: "clock", text: "Include how you felt in those moments")
                                TipRow(icon: "star", text: "Remember: this is for your healing, not theirs")
                            }
                        }
                        .padding(20)
                        .background(Color.white)
                        .cornerRadius(16)
                        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .onAppear {
            loadExistingReason()
        }
        .alert("Not saved yet.", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        }
        .overlay(
            // Toast overlay
            VStack {
                if showSavedToast {
                    HStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.white)
                        Text("Reason saved successfully!")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color(red: 0.647, green: 0.847, blue: 0.694)) // #A5D8B1
                    .cornerRadius(25)
                    .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
                Spacer()
            }
            .padding(.top, 80)
            .animation(.spring(response: 0.6, dampingFraction: 0.8), value: showSavedToast)
        )
    }
    
    private func saveReason() {
        // Simulate potential error for demo purposes
        if Int.random(in: 1...20) == 1 { // 5% chance of error
            showError = true
            return
        }
        
        // TODO: Save to Core Data
        // For now, just show success toast
        withAnimation {
            showSavedToast = true
        }
        
        // Hide toast after 2 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation {
                showSavedToast = false
            }
        }
    }
    
    private func loadExistingReason() {
        // TODO: Load from Core Data
        // For now, use a sample reason if available
        reasonText = ""
    }
}

struct TipRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundColor(Color(red: 0.945, green: 0.643, blue: 0.427)) // #F1A46D
                .frame(width: 20)
            
            Text(text)
                .font(.subheadline)
                .foregroundColor(.gray)
            
            Spacer()
        }
    }
}

#Preview {
    RememberWhyView()
}
