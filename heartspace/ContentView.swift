//
//  ContentView.swift
//  heartspace
//
//  Created by Jacob on 30/08/2025.
//

import SwiftUI
import CoreData
import UIKit
import Combine

// MARK: - Haptic Feedback Helper
func triggerHapticFeedback(style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
    let impactFeedback = UIImpactFeedbackGenerator(style: style)
    impactFeedback.impactOccurred()
}

// MARK: - Toast Notification
enum ToastType {
    case success, error, info
    
    var backgroundColor: Color {
        switch self {
        case .success: return Color(red: 0.647, green: 0.847, blue: 0.694) // #A5D8B1
        case .error: return Color(red: 1.0, green: 0.416, blue: 0.498) // #FF6A7F
        case .info: return Color(red: 0.482, green: 0.820, blue: 0.800) // #7BD1CC
        }
    }
    
    var icon: String {
        switch self {
        case .success: return "checkmark.circle.fill"
        case .error: return "exclamationmark.triangle.fill"
        case .info: return "info.circle.fill"
        }
    }
}

struct ToastView: View {
    let message: String
    let type: ToastType
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: type.icon)
                .font(.title3)
                .foregroundColor(Color.white)
            
            Text(message)
                .font(.system(size: 14))
                .foregroundColor(Color.white)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(type.backgroundColor)
        .cornerRadius(25)
        .shadow(radius: 4)
        .transition(.move(edge: .top).combined(with: .opacity))
    }
}

struct ContentView: View {
    @State private var hasCompletedOnboarding = true  // Skip onboarding for testing
    @State private var showOnboarding = false         // Skip onboarding for testing
    @EnvironmentObject var dataManager: DataManager

    var body: some View {
        // Skip onboarding screens for easier testing
        HomeView()
    }
}

// MARK: - Onboarding View
struct OnboardingView: View {
    @Binding var showOnboarding: Bool
    @Binding var hasCompletedOnboarding: Bool
    @State private var currentPage = 0
    @EnvironmentObject var dataManager: DataManager

    var body: some View {
        ZStack {
            // Background gradient - Navy theme
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.03, green: 0.06, blue: 0.14), // #081023 - darker navy (top)
                    Color(red: 0.05, green: 0.10, blue: 0.22)  // #0D1A38 - darker navy (bottom)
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
                            // Trigger haptic feedback for milestone
                            triggerHapticFeedback(style: .heavy)
                            
                            // Create initial data when onboarding is completed
                            dataManager.createProfile(nickname: nil, breakupDate: Date().addingTimeInterval(-47 * 24 * 60 * 60))
                            dataManager.createNoContact(startDate: Date().addingTimeInterval(-47 * 24 * 60 * 60))
                            dataManager.createDefaultSettings()
                            dataManager.createDefaultMilestones()
                            
                            // Clear any existing journal entries to start fresh
                            dataManager.clearAllJournalEntries()
                            
                            // Add a sample journal entry to demonstrate the layout
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                dataManager.createJournalEntry(content: "Not happy with how today went", tags: "reflection")
                            }
                            
                            withAnimation {
                                hasCompletedOnboarding = true
                                showOnboarding = false
                            }
                        }
                        .foregroundColor(Color.white)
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
                    .font(.system(size: 28))
                    .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278))
                    .multilineTextAlignment(.center)
                
                Text(page.subtitle)
                    .font(.system(size: 18))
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
    @State private var showKickList = false
    @State private var showIckList = false
    @State private var showRememberWhy = false
    @State private var showProgress = false
    @State private var showTextMyEx = false
    @State private var showAIChat = false
    @State private var showJournal = false
    @State private var showToast = false
    @State private var toastMessage = ""
    @State private var toastType: ToastType = .success
    @State private var selectedTab = 0 // Track current tab
    @EnvironmentObject var dataManager: DataManager

    private let bottomNavHeight: CGFloat = 88  // reserve space so slide-out can show full-screen while nav stays visible

    private func showToast(_ message: String, type: ToastType = .success) {
    toastMessage = message
    toastType = type
    showToast = true
    
    // Auto-hide toast after 3 seconds
    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
        withAnimation(.easeInOut(duration: 0.3)) {
            showToast = false
        }
    }
}

    var body: some View {
    ZStack {
        // Background gradient - Navy theme
        LinearGradient(
            gradient: Gradient(colors: [
                Color(red: 0.03, green: 0.06, blue: 0.14), // #081023 - darker navy
                Color(red: 0.05, green: 0.10, blue: 0.22)  // #0D1A38 - darker navy
            ]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
        
        VStack(spacing: 0) {
            // Top Header - Fixed and Sticky (only show on Home tab)
            if selectedTab == 0 {
                VStack(spacing: 0) {
                    HStack {
                        HStack(spacing: 12) {
                            Image(systemName: "heart.fill")
                                .font(.title)
                                .foregroundColor(Color(red: 1.0, green: 0.416, blue: 0.498)) // #FF6A7F - red heart
                            
                            Text("Heartspace")
                                .font(.system(size: 20))
                                .foregroundColor(Color.white)
                        }
                        
                        Spacer()
                        
                        HStack(spacing: 16) {
                            Button(action: {
                                triggerHapticFeedback(style: .light)
                                showAchievements = true
                            }) {
                                Image(systemName: "trophy.fill")
                                    .font(.title2)
                                    .foregroundColor(Color(red: 0.957, green: 0.843, blue: 0.404)) // #F4D767
                                    .frame(width: 44, height: 44)
                                    .background(Color(red: 0.12, green: 0.18, blue: 0.35)) // #1E2E59 - Navy button
                                    .clipShape(Circle())
                                    .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                            }
                            
                            Button(action: {
                                triggerHapticFeedback(style: .light)
                                showSettings = true
                            }) {
                                Image(systemName: "gearshape.fill")
                                    .font(.title2)
                                    .foregroundColor(Color.white)
                                    .frame(width: 44, height: 44)
                                    .background(Color(red: 0.12, green: 0.18, blue: 0.35)) // #1E2E59 - Navy button
                                    .clipShape(Circle())
                                    .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    .padding(.bottom, 20)
                    .background(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 0.03, green: 0.06, blue: 0.14), // #081023
                                Color(red: 0.05, green: 0.10, blue: 0.22)  // #0D1A38
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                }
                .zIndex(20) // keep header above slide-outs too
            }
            
            // Main Content Area - Changes based on selected tab
            ZStack {
                // Home Tab Content
                if selectedTab == 0 {
                    // No Contact Counter - COMPLETELY INDEPENDENT, FULL SCREEN WIDTH
                    NoContactCounterView(
                        showToast: { message, type in
                            showToast(message, type: type)
                        }, 
                        showRememberWhy: $showRememberWhy,
                        showIckList: $showIckList,
                        showTextMyEx: $showTextMyEx,
                        showAIChat: $showAIChat,
                        showSootheModal: $showSootheModal,
                        selectedTab: $selectedTab,
                        showJournal: $showJournal
                    )
                        .frame(maxWidth: .infinity, maxHeight: .infinity) // Use full screen dimensions
                        .ignoresSafeArea(edges: .horizontal) // Ignore only horizontal safe areas
                }
                
                // Progress Tab Content
                if selectedTab == 1 {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                
                // Community Tab Content
                if selectedTab == 2 {
                    CommunityView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                
                // Explore Tab Content
                if selectedTab == 3 {
                    ResourcesView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .zIndex(0) // Content behind navigation
            
            // Bottom Navigation - Fixed (must stay above slide-outs)
            BottomNavigationView(selectedTab: $selectedTab)
                .zIndex(20)
        }

        // Slide-in-from-right views - Above content but below bottom nav
        if showAIChat {
            SlideOutPanel(
                isPresented: $showAIChat,
                widthFraction: 1.0,
                maxWidth: 9999,
                bottomInset: bottomNavHeight, // Reserve space for bottom nav
                cornerRadius: 0 // fullscreen, no rounded corners
            ) {
                AIChatSupportView()
            }
            .zIndex(10)
            .transition(.move(edge: .trailing)) // slide in/out horizontally only
        }
        if showJournal {
            SlideOutPanel(
                isPresented: $showJournal,
                widthFraction: 1.0,
                maxWidth: 9999,
                bottomInset: bottomNavHeight, // Reserve space for bottom nav
                cornerRadius: 0
            ) {
                JournalListView(onDismiss: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        showJournal = false
                    }
                })
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .zIndex(10)
            .transition(.move(edge: .trailing))
        }
        if showTextMyEx {
            SlideOutPanel(
                isPresented: $showTextMyEx,
                widthFraction: 1.0,
                maxWidth: 9999,
                bottomInset: bottomNavHeight, // Reserve space for bottom nav
                cornerRadius: 0
            ) {
                TextMyExView(isPresented: $showTextMyEx)
            }
            .zIndex(10)
            .transition(.move(edge: .trailing))
        }
        if showIckList {
            SlideOutPanel(
                isPresented: $showIckList,
                widthFraction: 1.0,
                maxWidth: 9999,
                bottomInset: bottomNavHeight, // Reserve space for bottom nav
                cornerRadius: 0
            ) {
                IckListView()
            }
            .zIndex(10)
            .transition(.move(edge: .trailing))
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

    
    // Standard sheet presentations for other views
    .sheet(isPresented: $showRememberWhy) {
        RememberWhyView()
    }
    .sheet(isPresented: $showProgress) {
        ProgressView()
    }
    .onAppear {
        // Load data from CoreData
        dataManager.loadData()
        // Initial streak computation
        dataManager.updateNoContactStreak()
    }
    .overlay(
        // Toast Notification
        VStack {
            if showToast {
                ToastView(message: toastMessage, type: toastType)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            showToast = true
                        }
                    }
            }
            Spacer()
        }
        .padding(.top, 100)
        .zIndex(3)
    )
}
}
struct RingArc: Shape {
    var progress: Double        // 0...1
    var lineWidth: CGFloat

    var animatableData: Double {
    get { progress }
    set { progress = newValue }
}

func path(in rect: CGRect) -> Path {
    let p = max(0, min(progress, 1))
    let radius = min(rect.width, rect.height) / 2 - lineWidth / 2
    let center = CGPoint(x: rect.midX, y: rect.midY)
    let style = StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)

    // Exact handling for 0 or 1 to avoid any seam/gap artifacts
    if p <= 0 {
        return Path()
    }
    if p >= 1 {
        let circleRect = CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2)
        return Path(ellipseIn: circleRect).strokedPath(style)
    }

    var base = Path()
    base.addArc(
        center: center,
        radius: radius,
        startAngle: .degrees(-90),                 // seam at top
        endAngle: .degrees(-90 + p * 360),
        clockwise: false
    )
    return base.strokedPath(style)
    }
}

// MARK: - Time Unit Enum
enum TimeUnit: CaseIterable {
    case days, hours, minutes, seconds
}

// MARK: - Time Ring View (counter-style, clock-synced, higher contrast)
struct TimeRingView: View {
    let unit: TimeUnit
    let valueProvider: () -> (Int, String)

    private let lineWidth: CGFloat = 40
    private let size: CGFloat = 320   // outer diameter of the ring

    // Refresh rates tuned for efficiency
    private var interval: TimeInterval {
        switch unit {
        case .seconds: return 1.0       // update once per second
        case .minutes: return 1.0       // smooth minute increments
        case .hours:   return 5.0       // update every 5 seconds
        case .days:    return 30.0      // update every 30 seconds
        }
    }

    var body: some View {
    TimelineView(.periodic(from: .now, by: interval)) { ctx in
        ring(for: ctx.date)
    }
    }

    /// Fraction for each ring such that it completes exactly once per its unit.
    private func counterFraction(at date: Date) -> Double {
        let cal = Calendar.current
        let c = cal.dateComponents([.hour, .minute, .second, .nanosecond], from: date)
        let h = Double(c.hour ?? 0)
        let m = Double(c.minute ?? 0)
        let s = Double(c.second ?? 0)
        let ns = Double(c.nanosecond ?? 0)
        let subsec = s + ns / 1_000_000_000

        switch unit {
        case .seconds:
            // Progress within the current second
            return (ns / 1_000_000_000).truncatingRemainder(dividingBy: 1.0)
        case .minutes:
            // Progress within the current minute (completes every minute)
            return (subsec / 60.0).truncatingRemainder(dividingBy: 1.0)
        case .hours:
            // Progress within the current hour (completes every hour)
            return ((m * 60.0 + subsec) / 3600.0).truncatingRemainder(dividingBy: 1.0)
        case .days:
            // Progress within the current day (completes every day)
            return ((h * 3600.0 + m * 60.0 + subsec) / 86_400.0).truncatingRemainder(dividingBy: 1.0)
        }
    }

    @ViewBuilder
    private func ring(for date: Date) -> some View {
        let display = valueProvider()
        // Tiny epsilon avoids visual seams at exactly 0/1 with round caps
        let f = counterFraction(at: date)
        let clamped = max(0.0005, min(f, 0.9995))

        let style = StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)

        // Slightly punchier yet same-vibe gradient for better contrast on dark bg
        let gradient = AngularGradient(
            gradient: Gradient(stops: [
                .init(color: Color(red: 0.18, green: 0.95, blue: 0.95), location: 0.0),  // brighter teal
                .init(color: Color(red: 0.25, green: 0.65, blue: 1.00), location: 0.5),  // punchier blue
                .init(color: Color(red: 0.18, green: 0.95, blue: 0.95), location: 1.0)   // seamless loop
            ]),
            center: .center
        )

        ZStack {
        // Track (slightly lighter to pop the progress arc)
        Circle()
            .stroke(Color.white.opacity(0.14), lineWidth: lineWidth)
            .frame(width: size, height: size)

        // Progress arc (0° at top, clockwise)
        Circle()
            .stroke(gradient, style: style)
            .rotationEffect(.degrees(-90))
            .frame(width: size, height: size)
            .mask(
                Circle()
                    .trim(from: 0, to: CGFloat(clamped))
                    .stroke(style: style)
                    .rotationEffect(.degrees(-90))
                    .frame(width: size, height: size)
            )

        // Center labels (no-contact numbers), sized to fit the inner circle
        VStack(spacing: 12) {
            // Dynamically sized so it always fits within the inner ring
            let innerDiameter = size - (lineWidth * 2)
            let numberFontSize = innerDiameter * 0.44   // tuned for 2–4 digits
            let labelFontSize  = innerDiameter * 0.14

            Text("\(display.0)")
                .font(.system(size: numberFontSize))
                .foregroundColor(.white)
                .fontWeight(.black)
                .minimumScaleFactor(0.3)
                .allowsTightening(true)
                .lineLimit(1)
                .frame(width: innerDiameter * 0.9) // keep inside inner circle

            Text(display.1)
                .font(.system(size: labelFontSize))
                .foregroundColor(.white.opacity(0.9))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
        }
        .frame(width: size - lineWidth * 2, height: (size - lineWidth * 2) * 0.55)
    }
    }
}

// MARK: - No Contact Counter
struct NoContactCounterView: View {
    @EnvironmentObject var dataManager: DataManager
    @State private var selectedTimeUnit: TimeUnit = .days
    @Environment(\.scenePhase) private var scenePhase

    let showToast: (String, ToastType) -> Void
    @Binding var showRememberWhy: Bool
    @Binding var showIckList: Bool
    @Binding var showTextMyEx: Bool
    @Binding var showAIChat: Bool
    @Binding var showSootheModal: Bool
    @Binding var selectedTab: Int
    @Binding var showJournal: Bool


    /// Calculate elapsed time dynamically for live counters
    private func timeSinceNoContactStart() -> TimeInterval {
        guard let noContact = dataManager.noContact,
              let startDate = noContact.startDate else {
            return 0
        }
        return Date().timeIntervalSince(startDate)
    }

    private func displayValue(for unit: TimeUnit) -> (Int, String) {
        let elapsed = timeSinceNoContactStart()

        switch unit {
        case .seconds:
            return (Int(elapsed), "seconds")
        case .minutes:
            return (Int(elapsed / 60), "minutes")
        case .hours:
            return (Int(elapsed / 3600), "hours")
        case .days:
            return (Int(elapsed / 86_400), "days")
        }
    }

    var body: some View {
    ZStack {
        // Main scrollable content - optimized for smooth scrolling
        ScrollView(.vertical, showsIndicators: false) {
            LazyVStack(spacing: 0) {
                // Header text
                Text("Nathan, you've been no contact for")
                    .font(.system(size: 18))
                    .foregroundColor(Color.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
                    .padding(.top, 60) // Reduced padding above dashboard ring
                    .padding(.bottom, 20)
                
                // Multiple Time Rings with TabView - optimized for smooth scrolling
                TabView(selection: $selectedTimeUnit) {
                    ForEach(TimeUnit.allCases, id: \.self) { unit in
                        TimeRingView(
                            unit: unit,
                            valueProvider: { displayValue(for: unit) }
                        )
                        .tag(unit)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.2), value: selectedTimeUnit) // Faster, smoother animation
                .frame(height: 400) // Fixed height for rings
                .frame(maxWidth: .infinity) // Use full screen width
                .padding(.horizontal, 0) // Explicitly remove any horizontal padding
                .ignoresSafeArea(edges: .horizontal) // Use full screen width, ignore horizontal safe areas
                .padding(.bottom, 10) // Reduced padding below rings
                
                // Page indicator dots - optimized for smooth scrolling
                HStack(spacing: 12) {
                    ForEach(0..<TimeUnit.allCases.count, id: \.self) { index in
                        Circle()
                            .fill(TimeUnit.allCases[index] == selectedTimeUnit ? Color(red: 0.4, green: 0.7, blue: 1.0) : Color.gray.opacity(0.3))
                            .frame(width: 12, height: 12)
                            .animation(.easeInOut(duration: 0.15), value: selectedTimeUnit)
                    }
                }
                .padding(.bottom, 20) // Add spacing below dots
                
                // Rest of content in VStack - optimized for smooth scrolling
                VStack(spacing: 16) {
                    // Next goal
                    Text("next goal: 🌱 1 day (1 day left)")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.8))
                        .padding(.horizontal, 24)
                    
                    // Progress Bar - optimized rendering (no drawingGroup)
                    ProgressCardView()
                    
                    // Remember Why Card - optimized rendering (no drawingGroup)
                    RememberWhyCardView(showRememberWhy: $showRememberWhy)
                    
                    // Action Buttons Grid - optimized rendering (lighter shadows)
                    ActionButtonsGridView(selectedTab: $selectedTab, showIckList: $showIckList, showTextMyEx: $showTextMyEx, showAIChat: $showAIChat, showJournal: $showJournal)
                }
                .padding(.horizontal, 24) // Apply padding to buttons only
                .padding(.top, 12)
                .padding(.bottom, 120) // Add extra bottom padding to account for fixed panic button
            }
        }
        .padding(0) // Remove any inherited padding
        .ignoresSafeArea(edges: .horizontal) // Ensure full width
        
        // Fixed Panic Button at bottom
        VStack {
            Spacer()
            SootheButtonView(showModal: $showSootheModal)
                .padding(.horizontal, 24)
                .padding(.bottom, 20) // Position closer to bottom navigation
        }
    }
    // Update streak only when it matters (not every second)
    .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
        dataManager.updateNoContactStreak()
    }
    .onChange(of: scenePhase) { _, phase in
        if phase == .active {
            dataManager.updateNoContactStreak()
        }
    }
    }
}

// MARK: - Progress Card
struct ProgressCardView: View {
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Moving On Progress")
                    .font(.system(size: 18))
                    .foregroundColor(Color.white)
                
                Spacer()
                
                Text("68%")
                    .font(.system(size: 20))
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
                .font(.system(size: 14))
                .foregroundColor(.white.opacity(0.8))
        }
        .padding(28)
        .background(Color(red: 0.12, green: 0.18, blue: 0.35)) // #1E2E59 - Navy card
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Remember Why Card
struct RememberWhyCardView: View {
    @Binding var showRememberWhy: Bool

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "heart.fill")
                .font(.title2)
                .foregroundColor(Color.white)
                .frame(width: 48, height: 48)
                .background(Color(red: 0.957, green: 0.843, blue: 0.404)) // #F4D767
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Remember Why You Started")
                    .font(.system(size: 18))
                    .foregroundColor(Color.white)
                
                Text("Reflect on your reasons for this journey")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.8))
                
                Button("View Reasons →") {
                    triggerHapticFeedback(style: .light)
                    showRememberWhy = true
                }
                .font(.system(size: 14))
                .foregroundColor(Color(red: 1.0, green: 0.627, blue: 0.557)) // #FFA08E
            }
            
            Spacer()
        }
        .padding(28)
        .background(Color(red: 0.12, green: 0.18, blue: 0.35)) // #1E2E59 - Navy card
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
    }
}

// MARK: - Action Buttons Grid
struct ActionButtonsGridView: View {
    @Binding var selectedTab: Int
    @Binding var showIckList: Bool
    @Binding var showTextMyEx: Bool
    @Binding var showAIChat: Bool
    @Binding var showJournal: Bool

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 16) {
                ActionButton(
                    title: "Support",
                    icon: "message.fill",
                    colors: [Color(red: 0.90, green: 0.13, blue: 0.49),
                             Color(red: 0.71, green: 0.17, blue: 0.56)]
                ) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { showAIChat = true }
                }

                ActionButton(
                    title: "Journal",
                    icon: "book.fill",
                    colors: [Color(red: 0.13, green: 0.38, blue: 0.93),
                             Color(red: 0.09, green: 0.33, blue: 0.74)]
                ) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { showJournal = true }
                }
            }

            HStack(spacing: 16) {
                ActionButton(
                    title: "Text My Ex",
                    icon: "phone.fill",
                    colors: [Color(red: 0.18, green: 0.46, blue: 0.96),
                             Color(red: 0.11, green: 0.32, blue: 0.78)]
                ) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { showTextMyEx = true }
            }

            ActionButton(
                title: "Ick List",
                icon: "exclamationmark.circle.fill",
                colors: [Color(red: 0.93, green: 0.16, blue: 0.54),
                         Color(red: 0.74, green: 0.12, blue: 0.48)]
            ) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { showIckList = true }
            }
        }
    }
    }
}

struct ActionButton: View {
    let title: String
    let icon: String
    let colors: [Color]            // gradient colors (start -> end)
    let action: () -> Void

    var body: some View {
    Button {
        triggerHapticFeedback(style: .light)
        action()
    } label: {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            Text(title)
                .font(.system(size: 17))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, minHeight: 60, maxHeight: 60)
        .padding(.horizontal, 14)
        .background(
            LinearGradient(gradient: Gradient(colors: colors),
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        // Subtle beveled edge (light toward top-left, fades to clear)
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.white.opacity(0.28),
                                                    Color.white.opacity(0.10),
                                                    .clear]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        // Specular top highlight (very soft)
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [Color.white.opacity(0.18),
                                                    Color.white.opacity(0.06),
                                                    .clear]),
                        startPoint: .top,
                        endPoint: .center
                    )
                )
                .blendMode(.overlay)
                .allowsHitTesting(false)
        )
        // Faint inner bottom shadow for depth
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.black.opacity(0.35), lineWidth: 6)
                .blur(radius: 8)
                .offset(y: 2)
                .mask(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [.black, .clear]),
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                )
        )
        // Dual shadows: ground the button and add a tiny top lift
        .shadow(color: .black.opacity(0.26), radius: 12, x: 0, y: 8)
        .shadow(color: .white.opacity(0.06), radius: 1, x: 0, y: 1)
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
    }
}

// MARK: - Panic Mode Button
struct SootheButtonView: View {
    @Binding var showModal: Bool

    var body: some View {
    Button(action: {
        triggerHapticFeedback(style: .medium)
        showModal = true
    }) {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
            Text("Panic Mode")
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity, minHeight: 52, maxHeight: 52) // thinner like the example
        .background(Color(red: 0.8, green: 0.2, blue: 0.2))
        .clipShape(Capsule())
        .shadow(color: .black.opacity(0.12), radius: 18, x: 0, y: 10)
    }
    }
}

// MARK: - Bottom Navigation
struct BottomNavigationView: View {
    @Binding var selectedTab: Int

    var body: some View {
    HStack(spacing: 0) {
        ForEach(0..<4) { index in
            Button(action: {
                triggerHapticFeedback(style: .light)
                selectedTab = index
            }) {
                VStack(spacing: 4) {
                    Image(systemName: tabIcon(for: index))
                        .font(.title2)
                        .foregroundColor(selectedTab == index ? Color(red: 0.749, green: 0.953, blue: 0.376) : Color.white) // #BFF460
                    
                    Text(tabLabel(for: index))
                        .font(.system(size: 12))
                        .foregroundColor(selectedTab == index ? Color(red: 0.749, green: 0.953, blue: 0.376) : Color.white) // #BFF460
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
        }
    }
    .background(Color(red: 0.03, green: 0.06, blue: 0.14)) // #081023 - darker
    .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: -8)
    }

    private func tabIcon(for index: Int) -> String {
        switch index {
        case 0: return "house.fill"
        case 1: return "chart.line.uptrend.xyaxis"
        case 2: return "person.3.fill" // Changed back to "person.3.fill" for community
        case 3: return "safari.fill" // Changed from "book.fill" to "safari.fill" for explore
        default: return "house.fill"
        }
    }

    private func tabLabel(for index: Int) -> String {
        switch index {
        case 0: return "Home"
        case 1: return "Progress"
        case 2: return "Community" // Changed back to "Community"
        case 3: return "Explore" // Changed from "Resources" to "Explore"
        default: return "Home"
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
                .font(.system(size: 28))
                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278))
            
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
                .foregroundColor(Color.white)
            
            Text(title)
                .font(.system(size: 16))
                .foregroundColor(Color.white)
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

// MARK: - Text My Ex View
struct TextMyExView: View {
    @Binding var isPresented: Bool
    @State private var messageText = ""
    @State private var messages: [String] = []

    var body: some View {
    ZStack {
        // Background - Match the app theme
        Color(red: 0.05, green: 0.07, blue: 0.12) // darker navy
            .ignoresSafeArea()
        
        VStack(spacing: 0) {
            // Header - Left aligned with back button
            HStack {
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        isPresented = false
                    }
                }) {
                    Image(systemName: "arrow.left")
                        .font(.title2)
                        .foregroundColor(Color.white)
                        .frame(width: 40, height: 40)
                        .background(Color(red: 0.11, green: 0.16, blue: 0.23)) // #1D283A - brand-card
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.2), radius: 4, x: 0, y: 2)
                }
                
                Text("text my ex")
                    .font(.system(size: 28))
                    .foregroundColor(Color.white)
                    .padding(.leading, 16)
                
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 20)
            
            // Content
            VStack(spacing: 20) {
                Text("This is a safe space to type what you want to say. Nothing will be sent.")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
            
            // Messages display area
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(messages, id: \.self) { message in
                        HStack {
                            Text(message)
                                .font(.system(size: 16))
                                .foregroundColor(Color.white)
                                .padding(12)
                                .background(Color(red: 0.11, green: 0.16, blue: 0.23)) // #1D283A - brand-card
                                .cornerRadius(16)
                            
                            Spacer()
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
            
            // Input area
            HStack(spacing: 12) {
                TextField("Type your message...", text: $messageText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal, 20)
                
                Button("Send") {
                    if !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        messages.append(messageText)
                        messageText = ""
                    }
                }
                .foregroundColor(Color.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color(red: 0.482, green: 0.820, blue: 0.800))
                .cornerRadius(8)
                .disabled(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal, 20)
            
            Spacer()
            }
            .padding(.top, 20)
        }
    }
    }
}

// MARK: - Slide In From Right View
/// Slide-out drawer from the right sized to avoid covering the bottom nav.
struct SlideOutPanel<Content: View>: View {
    @Binding var isPresented: Bool
    var widthFraction: CGFloat = 1.0       // default full width
    var maxWidth: CGFloat = 9999
    var bottomInset: CGFloat = 0           // for bottom nav
    var cornerRadius: CGFloat = 0
    var allowBackgroundTapToDismiss = true
    @ViewBuilder var content: () -> Content

    var body: some View {
    GeometryReader { geo in
        let screenW = geo.size.width
        let panelW = min(maxWidth, screenW * widthFraction)
        let panelH = geo.size.height
        let bgColor = Color(red: 0.05, green: 0.07, blue: 0.12)
        // Extend by 2pt to avoid sub-pixel gaps above the bottom nav on some devices.
        let visibleHeight = panelH - bottomInset + 2

        ZStack(alignment: .top) {
            // Backdrop: aligned to top, never covers bottom bar area.
            if isPresented {
                Rectangle()
                    .fill(Color.black.opacity(0.4))
                    .frame(width: screenW, height: visibleHeight, alignment: .top)
                    .allowsHitTesting(true)
                    .onTapGesture {
                        if allowBackgroundTapToDismiss {
                            withAnimation(.spring(response: 0.24, dampingFraction: 0.95)) {
                                isPresented = false
                            }
                        }
                    }
            }

            // Panel: anchored to top, exactly height = screen - bottomInset.
            content()
                .frame(width: panelW, height: visibleHeight, alignment: .top)
                .background(bgColor)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .shadow(color: .black.opacity(0.2), radius: 14, x: -6, y: 0)
                .offset(x: isPresented ? 0 : panelW)  // horizontal only
        }
    }
    }
}

// MARK: - Community View
struct CommunityView: View {
    var body: some View {
        ZStack {
            // Background - Match the app theme
            Color(red: 0.05, green: 0.07, blue: 0.12) // darker navy
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header - Centered title
                HStack {
                Spacer()
                
                Text("community")
                    .font(.system(size: 28))
                    .foregroundColor(Color.white)
                
                Spacer()
                
                // Profile icon placeholder - exact match to HTML reference
                Button(action: {}) {
                    Image(systemName: "person.fill")
                        .font(.title3)
                        .foregroundColor(Color.white)
                        .frame(width: 40, height: 40)
                        .background(Color(red: 0.22, green: 0.74, blue: 0.97)) // #38BDF8 - brand-blue
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)
            .padding(.bottom, 20)
            }
            
            // Content Area
            ScrollView {
                VStack(spacing: 24) {
                    // Coming Soon Card
                    VStack(spacing: 16) {
                        Image(systemName: "person.3.fill")
                            .font(.system(size: 48))
                            .foregroundColor(Color(red: 0.749, green: 0.953, blue: 0.376)) // #BFF460
                        
                        Text("Community Coming Soon")
                            .font(.system(size: 24))
                            .foregroundColor(Color.white)
                        
                        Text("Connect with others on their healing journey. Share experiences, get support, and build meaningful connections.")
                            .font(.system(size: 16))
                            .foregroundColor(Color(red: 0.4, green: 0.4, blue: 0.4)) // #6B7280
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                    }
                    .padding(32)
                    .background(Color(red: 0.11, green: 0.16, blue: 0.23)) // #1D283A - brand-card
                    .cornerRadius(25)
                    .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                    
                    Spacer(minLength: 100) // Space for bottom navigation
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)
            }
        }
    }
}

#Preview {
ContentView()
.environmentObject(DataManager.shared)
}
