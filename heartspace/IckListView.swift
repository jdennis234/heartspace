//
//  IckListView.swift
//  heartspace
//
//  Created by Jacob on 30/08/2025.
//

import SwiftUI

struct IckListView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var newIckContent = ""
    @State private var showToast = false
    @State private var toastMessage = ""
    
    // Sample data for now (we'll integrate with Core Data later)
    @State private var ickItems = [
        "Always left dirty dishes in the sink",
        "Never listened when I was talking about my day",
        "Constantly checked their phone during dates",
        "Made fun of things I was passionate about",
        "Never said thank you or please"
    ]
    
    var body: some View {
        ZStack {
            // Background gradient matching HTML styling
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.969, green: 0.796, blue: 0.698), // #F7CBB2
                    Color(red: 0.831, green: 0.937, blue: 0.910)  // #D4EFE8
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(spacing: 0) {
                // Top Header
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                            .frame(width: 40, height: 40)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    }
                    
                    Spacer()
                    
                    Text("Ick List")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                    
                    Spacer()
                    
                    // Placeholder for symmetry
                    Color.clear
                        .frame(width: 40, height: 40)
                }
                .padding(.horizontal, 20)
                .padding(.top, 60)
                .padding(.bottom, 20)
                
                // Helper Text
                Text("Icks are things your ex did that made you feel unattracted to them. Writing them down can help you move forward.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)
                
                // Main Content
                ScrollView {
                    VStack(spacing: 20) {
                        // Add New Ick
                        VStack(spacing: 16) {
                            HStack(spacing: 12) {
                                TextField("Write an ick…", text: $newIckContent)
                                    .font(.body)
                                    .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                                
                                Button(action: addNewIck) {
                                    Text("Add")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 12)
                                        .background(
                                            LinearGradient(
                                                gradient: Gradient(colors: [
                                                    Color(red: 1.0, green: 0.627, blue: 0.557), // #FFA08E
                                                    Color(red: 0.945, green: 0.643, blue: 0.427) // #F1A46D
                                                ]),
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .cornerRadius(25)
                                        .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                                }
                                .disabled(newIckContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            }
                            .padding(20)
                            .background(Color.white)
                            .cornerRadius(24)
                            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                        }
                        .padding(.horizontal, 20)
                        
                        // Ick List Items
                        if ickItems.isEmpty {
                            // Empty State
                            VStack(spacing: 16) {
                                Image(systemName: "list.bullet")
                                    .font(.system(size: 48))
                                    .foregroundColor(.gray.opacity(0.6))
                                
                                Text("No icks added yet")
                                    .font(.title3)
                                    .fontWeight(.medium)
                                    .foregroundColor(.gray)
                                
                                Text("Add your first ick to start your list.")
                                    .font(.subheadline)
                                    .foregroundColor(.gray.opacity(0.8))
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.vertical, 60)
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(Array(ickItems.enumerated()), id: \.offset) { index, ick in
                                    IckListItemView(
                                        content: ick,
                                        onDelete: { deleteIck(at: index) }
                                    )
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    .padding(.bottom, 100)
                }
            }
            
            // Toast Notification
            if showToast {
                VStack {
                    HStack {
                        Spacer()
                        
                        Text(toastMessage)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .background(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                            .cornerRadius(25)
                            .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                        
                        Spacer()
                    }
                    .padding(.top, 80)
                    
                    Spacer()
                }
                .transition(.move(edge: .top).combined(with: .opacity))
                .zIndex(10)
            }
        }
        .navigationBarHidden(true)
    }
    
    private func addNewIck() {
        let content = newIckContent.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !content.isEmpty else { return }
        
        ickItems.append(content)
        newIckContent = ""
        
        showToastMessage("Added")
    }
    
    private func deleteIck(at index: Int) {
        guard index < ickItems.count else { return }
        ickItems.remove(at: index)
        showToastMessage("Removed")
    }
    
    private func showToastMessage(_ message: String) {
        toastMessage = message
        withAnimation(.easeInOut(duration: 0.3)) {
            showToast = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(.easeInOut(duration: 0.3)) {
                showToast = false
            }
        }
    }
}

struct IckListItemView: View {
    let content: String
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            // Drag Handle
            VStack(spacing: 2) {
                Rectangle()
                    .fill(Color.gray.opacity(0.4))
                    .frame(width: 8, height: 32)
                    .cornerRadius(4)
            }
            
            // Content
            Text(content)
                .font(.body)
                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Delete Button
            Button(action: onDelete) {
                Image(systemName: "trash")
                    .font(.subheadline)
                    .foregroundColor(Color(red: 1.0, green: 0.416, blue: 0.498)) // #FF6A7F
                    .frame(width: 40, height: 40)
                    .background(Color(red: 1.0, green: 0.416, blue: 0.498).opacity(0.1)) // #FF6A7F
                    .clipShape(Circle())
            }
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    IckListView()
}
