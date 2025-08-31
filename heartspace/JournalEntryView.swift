//
//  JournalEntryView.swift
//  heartspace
//
//  Created by Jacob on 30/08/2025.
//

import SwiftUI

struct JournalEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var dataManager: DataManager
    
    let entry: JournalEntry?
    @State private var content = ""
    @State private var tags = ""
    @State private var showDeleteAlert = false
    @State private var showError = false
    @State private var isEditing = false
    
    init(entry: JournalEntry? = nil) {
        self.entry = entry
        if let entry = entry {
            _content = State(initialValue: entry.content ?? "")
            _tags = State(initialValue: entry.tags ?? "")
            _isEditing = State(initialValue: true)
        }
    }
    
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
                
                VStack(spacing: 24) {
                    // Text Area
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Write about what's on your mind...")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                        
                        TextEditor(text: $content)
                            .font(.body)
                            .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47)
                            .padding(16)
                            .background(Color.white)
                            .cornerRadius(16)
                            .frame(minHeight: 300)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                        
                        // Tags Section
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Tags (optional)")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                            
                            TextField("e.g., progress, strength, morning", text: $tags)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .font(.subheadline)
                        }
                        
                        // Auto-save Status
                        if !content.isEmpty {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(Color(red: 0.647, green: 0.847, blue: 0.694)) // #A5D8B1
                                
                                Text("Auto-saved")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .padding(20)
                    .background(Color.white)
                    .cornerRadius(24)
                    .shadow(radius: 2)
                    
                    // Action Buttons
                    VStack(spacing: 16) {
                        if isEditing && entry != nil {
                            // Edit mode - Show Save and Delete
                            HStack(spacing: 16) {
                                Button(action: {
                                    deleteEntry()
                                }) {
                                    HStack(spacing: 8) {
                                        Image(systemName: "trash")
                                            .font(.title3)
                                        
                                        Text("Delete")
                                            .font(.title3)
                                            .fontWeight(.semibold)
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color.red)
                                    .cornerRadius(16)
                                    .shadow(radius: 4)
                                }
                                
                                Button(action: {
                                    saveEntry()
                                }) {
                                    HStack(spacing: 8) {
                                        Image(systemName: "checkmark")
                                            .font(.title3)
                                        
                                        Text("Save Changes")
                                            .font(.title3)
                                            .fontWeight(.semibold)
                                    }
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(LinearGradient(
                                        gradient: Gradient(colors: [
                                            Color(red: 0.647, green: 0.847, blue: 0.694), // #A5D8B1
                                            Color(red: 0.482, green: 0.820, blue: 0.800)  // #7BD1CC
                                        ]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ))
                                    .cornerRadius(16)
                                    .shadow(radius: 4)
                                }
                            }
                        } else {
                            // New entry mode - Show Save
                            Button(action: {
                                saveEntry()
                            }) {
                                HStack(spacing: 12) {
                                    Image(systemName: "plus")
                                        .font(.title2)
                                    
                                    Text("Save Entry")
                                        .font(.title3)
                                        .fontWeight(.semibold)
                                }
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color(red: 0.647, green: 0.847, blue: 0.694), // #A5D8B1
                                        Color(red: 0.482, green: 0.820, blue: 0.800)  // #7BD1CC
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ))
                                .cornerRadius(16)
                                .shadow(radius: 4)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                }
                .padding(.top, 20)
            }
            .navigationTitle(isEditing ? "Edit Entry" : "New Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                }
            }
        }
        .alert("Couldn't save right now. Try again.", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        }
        .alert("Delete Entry?", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                performDelete()
            }
        } message: {
            Text("This action cannot be undone. Are you sure you want to delete this entry?")
        }
    }
    
    private func saveEntry() {
        guard !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            showError = true
            return
        }
        
        let trimmedContent = content.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedTags = tags.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if let existingEntry = entry {
            // Update existing entry
            dataManager.updateJournalEntry(existingEntry, content: trimmedContent, tags: trimmedTags.isEmpty ? nil : trimmedTags)
        } else {
            // Create new entry
            dataManager.createJournalEntry(content: trimmedContent, tags: trimmedTags.isEmpty ? nil : trimmedTags)
        }
        
        dismiss()
    }
    
    private func deleteEntry() {
        showDeleteAlert = true
    }
    
    private func performDelete() {
        guard let entry = entry else { return }
        dataManager.deleteJournalEntry(entry)
        dismiss()
    }
}

#Preview {
    JournalEntryView()
        .environmentObject(DataManager.shared)
}
