//
//  JournalListView.swift
//  heartspace
//
//  Created by Jacob on 30/08/2025.
//

import SwiftUI

struct JournalListView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var dataManager: DataManager
    @State private var searchText = ""
    @State private var showNewEntry = false
    @State private var showKickList = false
    @State private var showTextMyEx = false
    @State private var selectedEntry: JournalEntry?
    var onDismiss: (() -> Void)? = nil
    
    var filteredEntries: [JournalEntry] {
        dataManager.searchJournalEntries(query: searchText)
    }
    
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
                VStack(spacing: 0) {
                    HStack {
                        Button(action: {
                            if let onDismiss = onDismiss {
                                onDismiss()
                            } else {
                                dismiss()
                            }
                        }) {
                            Image(systemName: "arrow.left")
                                .font(.title2)
                                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                                .frame(width: 40, height: 40)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        }
                        
                        Spacer()
                        
                        Text("Journal")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                        
                        Spacer()
                        
                        Button(action: {
                            // Show achievements
                        }) {
                            Image(systemName: "trophy.fill")
                                .font(.title2)
                                .foregroundColor(Color(red: 0.957, green: 0.843, blue: 0.404)) // #F4D767
                                .frame(width: 40, height: 40)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 40)
                    .padding(.bottom, 12)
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
                }
                .zIndex(1)
                
                // Scrollable Content
                ScrollView {
                    VStack(spacing: 24) {
                        // Search Bar
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.gray)
                                .padding(.leading, 16)
                            
                            TextField("Search entries...", text: $searchText)
                                .textFieldStyle(PlainTextFieldStyle())
                                .padding(.vertical, 12)
                            
                            Spacer()
                        }
                        .background(Color.white)
                        .cornerRadius(24)
                        .shadow(radius: 2)
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        
                        // Utility Cards
                        HStack(spacing: 16) {
                            Button(action: {
                                showKickList = true
                            }) {
                                VStack(spacing: 12) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.title2)
                                        .foregroundColor(.white)
                                        .frame(width: 40, height: 40)
                                        .background(Color(red: 0.647, green: 0.847, blue: 0.694)) // #A5D8B1
                                        .clipShape(Circle())
                                    
                                    Text("Kick List")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                                    
                                    Text("Recovery tasks")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(16)
                                .background(Color.white)
                                .cornerRadius(16)
                                .shadow(radius: 2)
                            }
                            
                            Button(action: {
                                showTextMyEx = true
                            }) {
                                VStack(spacing: 12) {
                                    Image(systemName: "message.fill")
                                        .font(.title2)
                                        .foregroundColor(.white)
                                        .frame(width: 40, height: 40)
                                        .background(Color(red: 0.945, green: 0.643, blue: 0.427)) // #F1A46D
                                        .clipShape(Circle())
                                    
                                    Text("Text My Ex")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                                    
                                    Text("Safe simulator")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(16)
                                .background(Color.white)
                                .cornerRadius(16)
                                .shadow(radius: 2)
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        // Journal Entries List
                        if filteredEntries.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "book.closed")
                                    .font(.system(size: 48))
                                    .foregroundColor(.gray)
                                
                                Text(searchText.isEmpty ? "No journal entries yet" : "No entries found")
                                    .font(.title3)
                                    .fontWeight(.medium)
                                    .foregroundColor(.gray)
                                
                                if searchText.isEmpty {
                                    Text("Start writing to track your healing journey")
                                        .font(.subheadline)
                                        .foregroundColor(.gray)
                                        .multilineTextAlignment(.center)
                                }
                            }
                            .padding(40)
                        } else {
                            LazyVStack(spacing: 16) {
                                ForEach(filteredEntries, id: \.self) { entry in
                                    JournalEntryCard(entry: entry) {
                                        selectedEntry = entry
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        // New Entry Button
                        Button(action: {
                            showNewEntry = true
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "plus")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                
                                Text("New Entry")
                                    .font(.title3)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                            }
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
                        .padding(.horizontal, 20)
                        .padding(.bottom, 100)
                    }
                }
                .zIndex(0)
            }
        }
        .sheet(isPresented: $showNewEntry) {
            JournalEntryView()
        }
        .sheet(item: $selectedEntry) { entry in
            JournalEntryView(entry: entry)
        }
        .sheet(isPresented: $showKickList) {
            Text("Kick List - Coming Soon")
                .font(.title)
                .padding()
        }
        .sheet(isPresented: $showTextMyEx) {
            Text("Text My Ex Simulator - Coming Soon")
                .font(.title)
                .padding()
        }
    }
}

struct JournalEntryCard: View {
    let entry: JournalEntry
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(formatDate(entry.createdDate))
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                    
                    Spacer()
                    
                    Text(formatTime(entry.createdDate))
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                if let content = entry.content {
                    Text(content)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                
                HStack {
                    if let tags = entry.tags, !tags.isEmpty {
                        ForEach(tags.components(separatedBy: ",").prefix(2), id: \.self) { tag in
                            Text(tag.trimmingCharacters(in: .whitespaces))
                                .font(.caption)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(tagColor(for: tag).opacity(0.2))
                                .foregroundColor(tagColor(for: tag))
                                .cornerRadius(12)
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(radius: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func formatDate(_ date: Date?) -> String {
        guard let date = date else { return "Unknown" }
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE dd MMM"
        return formatter.string(from: date)
    }
    
    private func formatTime(_ date: Date?) -> String {
        guard let date = date else { return "" }
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }
    
    private func tagColor(for tag: String) -> Color {
        let colors: [Color] = [
            Color(red: 0.647, green: 0.847, blue: 0.694), // #A5D8B1 - pistachio
            Color(red: 0.957, green: 0.843, blue: 0.404), // #F4D767 - sunflower
            Color(red: 0.482, green: 0.820, blue: 0.800), // #7BD1CC - lagoon
            Color(red: 1.0, green: 0.627, blue: 0.557),   // #FFA08E - melon
            Color(red: 0.945, green: 0.643, blue: 0.427)  // #F1A46D - tangerine
        ]
        
        let hash = abs(tag.hashValue)
        return colors[hash % colors.count]
    }
}

#Preview {
    JournalListView()
        .environmentObject(DataManager.shared)
}
