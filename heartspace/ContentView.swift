//
//  ContentView.swift
//  heartspace
//
//  Created by Jacob on 30/08/2025.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @State private var hasCompletedOnboarding = false
    @State private var showOnboarding = true
    @EnvironmentObject var dataManager: DataManager

    var body: some View {
        if showOnboarding {
            OnboardingView(showOnboarding: $showOnboarding, hasCompletedOnboarding: $hasCompletedOnboarding)
        } else {
            HomeView()
        }
    }
}

// MARK: - Onboarding View
struct OnboardingView: View {
    @Binding var showOnboarding: Bool
    @Binding var hasCompletedOnboarding: Bool
    @State private var currentPage = 0
    @EnvironmentObject var dataManager: DataManager
    
    private let onboardingPages = [
        OnboardingPage(
            title: "Welcome to Heartspace",
            subtitle: "Your safe space for healing and growth",
            imageName: "heart.fill",
            color: Color("AccentColor")
        ),
        OnboardingPage(
            title: "Track Your Progress",
            subtitle: "Monitor your no-contact streak and healing journey",
            imageName: "chart.line.uptrend.xyaxis",
            color: Color("AccentColor")
        ),
        OnboardingPage(
            title: "Find Support",
            subtitle: "Access tools and resources when you need them most",
            imageName: "hand.raised.fill",
            color: Color("AccentColor")
        )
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
            
            VStack(spacing: 40) {
                // Page indicator
                HStack(spacing: 8) {
                    ForEach(0..<onboardingPages.count, id: \.self) { index in
                        Circle()
                            .fill(index == currentPage ? Color("AccentColor") : Color.gray.opacity(0.3))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.top, 60)
                
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(0..<onboardingPages.count, id: \.self) { index in
                        OnboardingPageView(page: onboardingPages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                
                // Navigation buttons
                HStack {
                    if currentPage > 0 {
                        Button("Back") {
                            withAnimation {
                                currentPage -= 1
                            }
                        }
                        .foregroundColor(.gray)
                    }
                    
                    Spacer()
                    
                    if currentPage < onboardingPages.count - 1 {
                        Button("Next") {
                            withAnimation {
                                currentPage += 1
                            }
                        }
                        .foregroundColor(Color("AccentColor"))
                        .fontWeight(.semibold)
                    } else {
                        Button("Get Started") {
                            // Create initial data when onboarding is completed
                            dataManager.createProfile(nickname: nil, breakupDate: Date().addingTimeInterval(-47 * 24 * 60 * 60))
                            dataManager.createNoContact(startDate: Date().addingTimeInterval(-47 * 24 * 60 * 60))
                            dataManager.createDefaultSettings()
                            
                            // Create sample journal entries
                            dataManager.createJournalEntry(
                                content: "Had a really tough moment today when I saw their favorite coffee shop. But I walked past it and felt proud of myself for not going in. Small victories matter.",
                                tags: "progress, strength"
                            )
                            dataManager.createJournalEntry(
                                content: "Morning reflection: I'm learning to enjoy my own company again. Made breakfast just for me and actually enjoyed the quiet. It's getting easier.",
                                tags: "morning, self-care"
                            )
                            dataManager.createJournalEntry(
                                content: "Feeling grateful today. Called my sister and we talked for hours. It's nice to remember I have people who care about me unconditionally.",
                                tags: "gratitude, family"
                            )
                            dataManager.createJournalEntry(
                                content: "Late night thoughts. Sometimes I still miss what we had, but I'm starting to miss who I was before more. That's progress, right?",
                                tags: "reflection, growth"
                            )
                            
                            withAnimation {
                                hasCompletedOnboarding = true
                                showOnboarding = false
                            }
                        }
                        .foregroundColor(.white)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 16)
                        .background(Color("AccentColor"))
                        .cornerRadius(25)
                    }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 60)
            }
        }
    }
}

struct OnboardingPage {
    let title: String
    let subtitle: String
    let imageName: String
    let color: Color
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: page.imageName)
                .font(.system(size: 80))
                .foregroundColor(page.color)
                .padding(.top, 60)
            
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                    .multilineTextAlignment(.center)
                
                Text(page.subtitle)
                    .font(.title3)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Spacer()
        }
    }
}

// MARK: - Home View
struct HomeView: View {
    @State private var showSootheModal = false
    @State private var showSettings = false
    @State private var showAchievements = false
    @State private var showJournal = false
    @EnvironmentObject var dataManager: DataManager
    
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
                // Top Header - Fixed and Sticky
                VStack(spacing: 0) {
                    HStack {
                        Button(action: {
                            showSettings = true
                        }) {
                            Image(systemName: "gearshape.fill")
                                .font(.title2)
                                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                                .frame(width: 36, height: 36)
                                .background(Color.white)
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
                        }
                        
                        Spacer()
                        
                        Text("Move On")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                        
                        Spacer()
                        
                        Button(action: {
                            showAchievements = true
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
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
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
                .zIndex(1) // Ensure header stays on top
                
                // Scrollable Content Area
                ScrollView {
                    VStack(spacing: 24) {
                        // No Contact Counter
                        NoContactCounterView()
                        
                        // Progress Bar
                        ProgressCardView()
                        
                        // Daily Pledge Card
                        DailyPledgeCardView()
                        
                        // Remember Why Card
                        RememberWhyCardView()
                        
                        // Action Buttons Grid
                        ActionButtonsGridView(showJournal: $showJournal)
                        
                        // Soothe Button
                        SootheButtonView(showModal: $showSootheModal)
                        
                        // Emergency Support Button
                        EmergencySupportButtonView()
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 100)
                }
                .zIndex(0) // Content scrolls behind header
                
                // Bottom Navigation - Fixed
                BottomNavigationView()
                    .zIndex(1) // Ensure navigation stays on top
            }
        }
        .sheet(isPresented: $showSootheModal) {
            SootheModalView()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showAchievements) {
            AchievementsView()
        }
        .sheet(isPresented: $showJournal) {
            JournalListView()
        }
        .onAppear {
            // Update the no-contact streak when view appears
            dataManager.updateNoContactStreak()
        }
    }
}

// MARK: - No Contact Counter
struct NoContactCounterView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var currentTime = Date()
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var days: Int {
        dataManager.getNoContactDays()
    }
    
    var hours: Int {
        dataManager.getNoContactHours()
    }
    
    var minutes: Int {
        dataManager.getNoContactMinutes()
    }
    
    var seconds: Int {
        dataManager.getNoContactSeconds()
    }
    
    var progress: Double {
        min(Double(days) / 100.0, 1.0) // Cap at 100 days for progress bar
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Text("No Contact Streak")
                .font(.title3)
                .fontWeight(.medium)
                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
            
            if dataManager.noContact != nil {
                VStack(spacing: 8) {
                    Text("\(days)")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                    
                    Text("Days")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    Text(String(format: "%02d:%02d:%02d", hours, minutes, seconds))
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                }
                
                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 8)
                            .cornerRadius(4)
                        
                        Rectangle()
                            .fill(LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 0.647, green: 0.847, blue: 0.694), // #A5D8B1
                                    Color(red: 0.482, green: 0.820, blue: 0.800)  // #7BD1CC
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                            .frame(width: geometry.size.width * progress, height: 8)
                            .cornerRadius(4)
                    }
                }
                .frame(height: 8)
                
                Text("You're doing amazing! Keep going strong 💪")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
            } else {
                VStack(spacing: 16) {
                    Text("Timer unavailable")
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundColor(.gray)
                    
                    Button("Try Again") {
                        dataManager.createNoContact(startDate: Date().addingTimeInterval(-47 * 24 * 60 * 60))
                        dataManager.updateNoContactStreak()
                    }
                    .foregroundColor(Color("AccentColor"))
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color("AccentColor").opacity(0.1))
                    .cornerRadius(20)
                }
            }
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(radius: 2)
        .onReceive(timer) { _ in
            currentTime = Date()
            dataManager.updateNoContactStreak()
        }
    }
}

// MARK: - Progress Card
struct ProgressCardView: View {
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Moving On Progress")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                
                Spacer()
                
                Text("68%")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color(red: 1.0, green: 0.627, blue: 0.557)) // #FFA08E
            }
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 12)
                        .cornerRadius(6)
                    
                    Rectangle()
                        .fill(LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 1.0, green: 0.627, blue: 0.557), // #FFA08E
                                Color(red: 0.945, green: 0.643, blue: 0.427) // #F1A46D
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        ))
                        .frame(width: geometry.size.width * 0.68, height: 12)
                        .cornerRadius(6)
                }
            }
            .frame(height: 12)
            
            Text("Healing Phase - You're making great progress")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(radius: 2)
    }
}

// MARK: - Remember Why Card
struct RememberWhyCardView: View {
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "heart.fill")
                .font(.title2)
                .foregroundColor(.white)
                .frame(width: 48, height: 48)
                .background(Color(red: 0.957, green: 0.843, blue: 0.404)) // #F4D767
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Remember Why You Started")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                
                Text("Reflect on your reasons for this journey")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                
                Button("View Reasons →") {
                    // Action to view reasons
                }
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(Color(red: 1.0, green: 0.627, blue: 0.557)) // #FFA08E
            }
            
            Spacer()
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(radius: 2)
    }
}

// MARK: - Action Buttons Grid
struct ActionButtonsGridView: View {
    @Binding var showJournal: Bool
    
    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                ActionButton(
                    title: "Support",
                    icon: "message.fill",
                    color: Color(red: 0.482, green: 0.820, blue: 0.800), // #7BD1CC
                    action: { /* Support action */ }
                )
                
                ActionButton(
                    title: "Journal",
                    icon: "book.fill",
                    color: Color(red: 0.647, green: 0.847, blue: 0.694), // #A5D8B1
                    action: { showJournal = true }
                )
            }
            
            HStack(spacing: 16) {
                ActionButton(
                    title: "Text My Ex",
                    icon: "message.fill",
                    color: Color(red: 0.945, green: 0.643, blue: 0.427), // #F1A46D
                    action: { /* Text My Ex action */ }
                )
                
                ActionButton(
                    title: "Ick List",
                    icon: "list.bullet",
                    color: Color(red: 1.0, green: 0.627, blue: 0.557), // #FFA08E
                    action: { /* Ick List action */ }
                )
            }
        }
    }
}

struct ActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(.white)
                    .frame(width: 40, height: 40)
                    .background(color)
                    .clipShape(Circle())
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
            }
            .frame(maxWidth: .infinity)
            .padding(16)
            .background(Color.white)
            .cornerRadius(16)
            .shadow(radius: 2)
        }
    }
}

// MARK: - Soothe Button
struct SootheButtonView: View {
    @Binding var showModal: Bool
    
    var body: some View {
        Button(action: {
            showModal = true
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
    }
}

// MARK: - Emergency Support Button
struct EmergencySupportButtonView: View {
    var body: some View {
        Button(action: {
            // Emergency support action
        }) {
            HStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.title2)
                    .foregroundColor(.white)
                
                Text("Emergency Support")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color(red: 1.0, green: 0.416, blue: 0.498)) // #FF6A7F
            .cornerRadius(16)
            .shadow(radius: 4)
        }
    }
}

// MARK: - Bottom Navigation
struct BottomNavigationView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<4) { index in
                Button(action: {
                    selectedTab = index
                }) {
                    Image(systemName: tabIcon(for: index))
                        .font(.title2)
                        .foregroundColor(selectedTab == index ? Color(red: 0.749, green: 0.953, blue: 0.376) : Color.white) // #BFF460
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 12)
        .background(Color(red: 0.071, green: 0.078, blue: 0.086)) // #121416
        .cornerRadius(16)
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
    }
    
    private func tabIcon(for index: Int) -> String {
        switch index {
        case 0: return "house.fill"
        case 1: return "chart.line.uptrend.xyaxis"
        case 2: return "person.3.fill"
        case 3: return "book.fill"
        default: return "house.fill"
        }
    }
}

// MARK: - Soothe Modal
struct SootheModalView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Text("Soothe Yourself")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                    SootheOptionButton(
                        title: "Breathe",
                        icon: "lungs.fill",
                        colors: [Color(red: 0.647, green: 0.847, blue: 0.694), Color(red: 0.482, green: 0.820, blue: 0.800)]
                    )
                    
                    SootheOptionButton(
                        title: "Ground",
                        icon: "eye.fill",
                        colors: [Color(red: 0.945, green: 0.643, blue: 0.427), Color(red: 1.0, green: 0.627, blue: 0.557)]
                    )
                    
                    SootheOptionButton(
                        title: "Affirmation",
                        icon: "heart.fill",
                        colors: [Color(red: 0.957, green: 0.843, blue: 0.404), Color(red: 0.945, green: 0.643, blue: 0.427)]
                    )
                    
                    SootheOptionButton(
                        title: "Quick Tip",
                        icon: "lightbulb.fill",
                        colors: [Color(red: 1.0, green: 0.627, blue: 0.557), Color(red: 1.0, green: 0.416, blue: 0.498)]
                    )
                }
                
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

struct SootheOptionButton: View {
    let title: String
    let icon: String
    let colors: [Color]
    @State private var showError = false
    
    var body: some View {
        Button(action: {
            // Simulate potential error for demo purposes
            if Int.random(in: 1...10) == 1 { // 10% chance of error
                showError = true
            }
        }) {
            VStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title)
                    .foregroundColor(.white)
                
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .background(LinearGradient(
                gradient: Gradient(colors: colors),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ))
            .cornerRadius(16)
        }
        .alert("Couldn't load this exercise. Pick another.", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        }
    }
}

// MARK: - Daily Pledge Card
struct DailyPledgeCardView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var showError = false
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "sun.max.fill")
                    .font(.title2)
                    .foregroundColor(.white)
                    .frame(width: 48, height: 48)
                    .background(Color(red: 0.945, green: 0.643, blue: 0.427)) // #F1A46D
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Today's Pledge")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                    
                    Text(dataManager.getTodaysPledge())
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                }
                
                Spacer()
                
                Button(action: {
                    dataManager.markPledgeCompleted()
                }) {
                    Image(systemName: dataManager.isPledgeCompletedToday() ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundColor(dataManager.isPledgeCompletedToday() ? Color(red: 0.647, green: 0.847, blue: 0.694) : Color.gray) // #A5D8B1
                }
                .alert("Couldn't save right now. Try again.", isPresented: $showError) {
                    Button("OK", role: .cancel) { }
                }
            }
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(radius: 2)
    }
}

#Preview {
    ContentView()
}
