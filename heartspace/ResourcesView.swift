//
//  ResourcesView.swift
//  heartspace
//
//  Created by Jacob on 30/08/2025.
//

import SwiftUI

struct ResourcesView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var showAIChat = false
    @State private var showIckList = false
    @State private var showRememberWhy = false
    @State private var showBreathingExercise = false
    @State private var showDailyCheckin = false
    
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
                        // Search Bar
                        SearchBarView(searchText: $searchText)
                        
                        // Featured Resources
                        FeaturedResourcesSection()
                        
                        // Resource Categories
                        ResourceCategoriesSection(
                            showAIChat: $showAIChat,
                            showIckList: $showIckList,
                            showRememberWhy: $showRememberWhy
                        )
                        
                        // Recent Articles
                        RecentArticlesSection()
                        
                        // Quick Tools
                        QuickToolsSection(
                            showBreathingExercise: $showBreathingExercise,
                            showDailyCheckin: $showDailyCheckin,
                            showAIChat: $showAIChat
                        )
                        
                        // Soothe Me Button
                        SootheMeSection()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 100)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        dismiss()
                    }) {
                        Image(systemName: "arrow.left")
                            .font(.title2)
                            .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                            .frame(width: 36, height: 36)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    }
                }
                
                ToolbarItem(placement: .principal) {
                    Text("Resources")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        // Show achievements
                    }) {
                        Image(systemName: "trophy.fill")
                            .font(.title2)
                            .foregroundColor(Color(red: 0.957, green: 0.843, blue: 0.404)) // #F4D767
                            .frame(width: 36, height: 36)
                            .background(Color.white)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                    }
                }
            }
        }
        .sheet(isPresented: $showAIChat) {
            AIChatSupportView()
        }
        .sheet(isPresented: $showIckList) {
            IckListView()
        }
        .sheet(isPresented: $showRememberWhy) {
            RememberWhyView()
        }
        .sheet(isPresented: $showBreathingExercise) {
            BreathingExerciseView()
        }
        .sheet(isPresented: $showDailyCheckin) {
            DailyCheckinView()
        }
    }
}

// MARK: - Search Bar
struct SearchBarView: View {
    @Binding var searchText: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .font(.title3)
                .foregroundColor(.gray)
            
            TextField("Search resources...", text: $searchText)
                .textFieldStyle(PlainTextFieldStyle())
                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
            
            Button(action: {
                // Filter action
            }) {
                Image(systemName: "line.3.horizontal.decrease.circle.fill")
                    .font(.title3)
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .background(Color(red: 0.647, green: 0.847, blue: 0.694)) // #A5D8B1
                    .clipShape(Circle())
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(radius: 2)
    }
}

// MARK: - Featured Resources
struct FeaturedResourcesSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Featured Resources")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
            
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Recovery Guide")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("Complete step-by-step guide to healing and moving forward")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.9))
                        .lineLimit(2)
                    
                    Button("Read Now") {
                        // Open recovery guide
                    }
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color(red: 1.0, green: 0.627, blue: 0.557)) // #FFA08E
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.white)
                    .cornerRadius(12)
                }
                
                Spacer()
                
                Image(systemName: "book.open")
                    .font(.title)
                    .foregroundColor(.white)
                    .frame(width: 48, height: 48)
                    .background(Color.white.opacity(0.2))
                    .clipShape(Circle())
            }
            .padding(24)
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
            .cornerRadius(24)
        }
    }
}

// MARK: - Resource Categories
struct ResourceCategoriesSection: View {
    @Binding var showAIChat: Bool
    @Binding var showIckList: Bool
    @Binding var showRememberWhy: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Browse Categories")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                CategoryCard(
                    title: "Articles",
                    subtitle: "Expert advice & tips",
                    icon: "newspaper",
                    color: Color(red: 0.482, green: 0.820, blue: 0.800), // #7BD1CC
                    action: { /* Open articles */ }
                )
                
                CategoryCard(
                    title: "Tools",
                    subtitle: "Interactive exercises",
                    icon: "wrench.and.screwdriver",
                    color: Color(red: 0.957, green: 0.843, blue: 0.404), // #F4D767
                    action: { /* Open tools */ }
                )
                
                CategoryCard(
                    title: "Support Groups",
                    subtitle: "Connect with others",
                    icon: "person.3",
                    color: Color(red: 0.647, green: 0.847, blue: 0.694), // #A5D8B1
                    action: { /* Open support groups */ }
                )
                
                CategoryCard(
                    title: "Crisis Help",
                    subtitle: "Immediate support",
                    icon: "phone",
                    color: Color(red: 1.0, green: 0.416, blue: 0.498), // #FF6A7F
                    action: { /* Open crisis help */ }
                )
            }
        }
    }
}

struct CategoryCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(color)
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(radius: 2)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Recent Articles
struct RecentArticlesSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Articles")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                
                Spacer()
                
                Button("View All") {
                    // View all articles
                }
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(Color(red: 1.0, green: 0.627, blue: 0.557)) // #FFA08E
            }
            
            VStack(spacing: 16) {
                ArticleCard(
                    title: "5 Signs You're Ready to Move Forward",
                    description: "Learn to recognize when you're making real progress in your healing journey.",
                    readTime: "5 min read",
                    icon: "heart.fill",
                    colors: [Color(red: 0.647, green: 0.847, blue: 0.694), Color(red: 0.482, green: 0.820, blue: 0.800)]
                )
                
                ArticleCard(
                    title: "Understanding Your Emotions During Recovery",
                    description: "Navigate the complex feelings that come with healing and growth.",
                    readTime: "7 min read",
                    icon: "brain.head.profile",
                    colors: [Color(red: 0.945, green: 0.643, blue: 0.427), Color(red: 0.957, green: 0.843, blue: 0.404)]
                )
                
                ArticleCard(
                    title: "Building Healthy Boundaries",
                    description: "Essential strategies for protecting your emotional well-being.",
                    readTime: "6 min read",
                    icon: "shield.lefthalf.filled",
                    colors: [Color(red: 1.0, green: 0.627, blue: 0.557), Color(red: 1.0, green: 0.416, blue: 0.498)]
                )
            }
        }
    }
}

struct ArticleCard: View {
    let title: String
    let description: String
    let readTime: String
    let icon: String
    let colors: [Color]
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.white)
                .frame(width: 64, height: 64)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: colors),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                    .lineLimit(2)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(2)
                
                HStack {
                    Text(readTime)
                        .font(.caption)
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    Button("Read →") {
                        // Open article
                    }
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(Color(red: 1.0, green: 0.627, blue: 0.557)) // #FFA08E
                }
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(radius: 2)
    }
}

// MARK: - Quick Tools
struct QuickToolsSection: View {
    @Binding var showBreathingExercise: Bool
    @Binding var showDailyCheckin: Bool
    @Binding var showAIChat: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Tools")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
            
            VStack(spacing: 12) {
                QuickToolButton(
                    title: "Breathing Exercise",
                    icon: "lungs.fill",
                    colors: [Color(red: 0.647, green: 0.847, blue: 0.694), Color(red: 0.482, green: 0.820, blue: 0.800)],
                    action: { showBreathingExercise = true }
                )
                
                QuickToolButton(
                    title: "Daily Check-in",
                    icon: "checklist",
                    colors: [Color(red: 0.957, green: 0.843, blue: 0.404), Color(red: 0.945, green: 0.643, blue: 0.427)],
                    action: { showDailyCheckin = true }
                )
                
                QuickToolButton(
                    title: "Ask AI Helper",
                    icon: "questionmark.circle",
                    colors: [Color(red: 1.0, green: 0.627, blue: 0.557), Color(red: 1.0, green: 0.416, blue: 0.498)],
                    action: { showAIChat = true }
                )
            }
            .padding(16)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(radius: 2)
        }
    }
}

struct QuickToolButton: View {
    let title: String
    let icon: String
    let colors: [Color]
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                HStack(spacing: 12) {
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundColor(.white)
                    
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.white)
            }
            .padding(12)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: colors),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Soothe Me Button
struct SootheMeSection: View {
    var body: some View {
        Button(action: {
            // Show soothe modal
        }) {
            HStack(spacing: 12) {
                Image(systemName: "leaf.fill")
                    .font(.title2)
                    .foregroundColor(.white)
                
                Text("Soothe Me")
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
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Placeholder Views
struct BreathingExerciseView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Text("Breathing Exercise")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                
                Text("Coming Soon")
                    .font(.title2)
                    .foregroundColor(.gray)
                
                Spacer()
            }
            .padding(24)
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

struct DailyCheckinView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Text("Daily Check-in")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                
                Text("Coming Soon")
                    .font(.title2)
                    .foregroundColor(.gray)
                
                Spacer()
            }
            .padding(24)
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

#Preview {
    ResourcesView()
}
