//
//  KickListView.swift
//  heartspace
//
//  Created by Jacob on 30/08/2025.
//

import SwiftUI

struct KickListView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var kickListItems: [KickListItemData] = []
    @State private var newItemContent = ""
    @State private var showToast = false
    @State private var toastMessage = ""
    
    // Sample data for now (we'll integrate with Core Data later)
    @State private var sampleItems = [
        KickListItemData(id: UUID(), content: "Exercise for 30 minutes", isCompleted: false, order: 0),
        KickListItemData(id: UUID(), content: "Read 10 pages of a book", isCompleted: true, order: 1),
        KickListItemData(id: UUID(), content: "Call a friend or family member", isCompleted: false, order: 2),
        KickListItemData(id: UUID(), content: "Write in journal", isCompleted: false, order: 3),
        KickListItemData(id: UUID(), content: "Practice meditation", isCompleted: true, order: 4)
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
                    
                    Text("Kick List")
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
                Text("These are tasks and actions that will help you move forward and build a healthier life.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 20)
                
                // Main Content
                ScrollView {
                    VStack(spacing: 20) {
                        // Add New Item
                        VStack(spacing: 16) {
                            HStack(spacing: 12) {
                                TextField("Write a task…", text: $newItemContent)
                                    .font(.body)
                                    .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                                
                                Button(action: addNewItem) {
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
                                .disabled(newItemContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            }
                            .padding(20)
                            .background(Color.white)
                            .cornerRadius(24)
                            .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                        }
                        .padding(.horizontal, 20)
                        
                        // Kick List Items
                        if sampleItems.isEmpty {
                            // Empty State
                            VStack(spacing: 16) {
                                Image(systemName: "list.bullet")
                                    .font(.system(size: 48))
                                    .foregroundColor(.gray.opacity(0.6))
                                
                                Text("No tasks added yet")
                                    .font(.title3)
                                    .fontWeight(.medium)
                                    .foregroundColor(.gray)
                                
                                Text("Add your first task to start your kick list.")
                                    .font(.subheadline)
                                    .foregroundColor(.gray.opacity(0.8))
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.vertical, 60)
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(sampleItems.sorted(by: { $0.order < $1.order })) { item in
                                    KickListItemView(
                                        item: item,
                                        onToggle: { toggleItem(item) },
                                        onDelete: { deleteItem(item) }
                                    )
                                }
                                .onMove(perform: moveItems)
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
    
    private func addNewItem() {
        let content = newItemContent.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !content.isEmpty else { return }
        
        let newItem = KickListItemData(
            id: UUID(),
            content: content,
            isCompleted: false,
            order: sampleItems.count
        )
        
        sampleItems.append(newItem)
        newItemContent = ""
        
        showToastMessage("Added")
    }
    
    private func toggleItem(_ item: KickListItemData) {
        if let index = sampleItems.firstIndex(where: { $0.id == item.id }) {
            sampleItems[index].isCompleted.toggle()
            
            let message = sampleItems[index].isCompleted ? "Completed" : "Unchecked"
            showToastMessage(message)
        }
    }
    
    private func deleteItem(_ item: KickListItemData) {
        sampleItems.removeAll { $0.id == item.id }
        showToastMessage("Removed")
    }
    
    private func moveItems(from source: IndexSet, to destination: Int) {
        var sortedItems = sampleItems.sorted(by: { $0.order < $1.order })
        sortedItems.move(fromOffsets: source, toOffset: destination)
        
        // Update order values
        for (index, item) in sortedItems.enumerated() {
            if let itemIndex = sampleItems.firstIndex(where: { $0.id == item.id }) {
                sampleItems[itemIndex].order = index
            }
        }
        
        showToastMessage("Reordered")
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

struct KickListItemView: View {
    let item: KickListItemData
    let onToggle: () -> Void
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
            
            // Checkbox
            Button(action: onToggle) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(item.isCompleted ? Color(red: 0.647, green: 0.847, blue: 0.694) : Color.gray) // #A5D8B1
            }
            
            // Content
            Text(item.content)
                .font(.body)
                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                .strikethrough(item.isCompleted)
                .opacity(item.isCompleted ? 0.6 : 1.0)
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

// Data model for KickList items (temporary until Core Data integration)
struct KickListItemData: Identifiable {
    let id: UUID
    var content: String
    var isCompleted: Bool
    var order: Int
}

#Preview {
    KickListView()
}
