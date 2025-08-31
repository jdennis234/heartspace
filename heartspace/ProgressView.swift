//
//  ProgressView.swift
//  heartspace
//
//  Created by Jacob on 30/08/2025.
//

import SwiftUI

struct ProgressView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var dataManager: DataManager
    @State private var showRecoveryTimeline = false
    
    // Calculate progress based on no-contact days
    var progressPercentage: Double {
        let days = dataManager.getNoContactDays()
        return min(Double(days) / 100.0, 1.0) // Cap at 100 days for progress
    }
    
    // Calculate estimated completion date (assuming 90 days for full recovery)
    var estimatedCompletionDate: Date {
        let days = dataManager.getNoContactDays()
        let remainingDays = max(90 - days, 0)
        return Calendar.current.date(byAdding: .day, value: remainingDays, to: Date()) ?? Date()
    }
    
    // Format the estimated date
    var formattedCompletionDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d'rd'"
        return formatter.string(from: estimatedCompletionDate)
    }
    
    // Determine current recovery stage
    var currentStage: RecoveryStage {
        let days = dataManager.getNoContactDays()
        switch days {
        case 0...7:
            return RecoveryStage(
                name: "Initial Shock",
                description: "This phase involves processing the immediate emotions and adjusting to the new reality. It's normal to feel overwhelmed and uncertain.",
                daysInStage: days,
                icon: "bolt.fill",
                color: Color(red: 1.0, green: 0.416, blue: 0.498) // #FF6A7F
            )
        case 8...21:
            return RecoveryStage(
                name: "Emotional Instability",
                description: "This phase involves processing difficult emotions and learning to stabilize your emotional responses. It's normal to feel overwhelmed during this time.",
                daysInStage: days - 7,
                icon: "star.fill",
                color: Color(red: 0.957, green: 0.843, blue: 0.404) // #F4D767
            )
        case 22...45:
            return RecoveryStage(
                name: "Acceptance & Growth",
                description: "You're beginning to accept the situation and focus on personal growth. This is where real healing begins.",
                daysInStage: days - 21,
                icon: "leaf.fill",
                color: Color(red: 0.647, green: 0.847, blue: 0.694) // #A5D8B1
            )
        case 46...90:
            return RecoveryStage(
                name: "Moving Forward",
                description: "You're actively building your new life and finding joy in independence. The past relationship feels more distant.",
                daysInStage: days - 45,
                icon: "arrow.up.circle.fill",
                color: Color(red: 0.482, green: 0.820, blue: 0.800) // #7BD1CC
            )
        default:
            return RecoveryStage(
                name: "Fully Moved On",
                description: "Congratulations! You've successfully moved on and are ready for new beginnings.",
                daysInStage: days - 90,
                icon: "checkmark.circle.fill",
                color: Color(red: 0.647, green: 0.847, blue: 0.694) // #A5D8B1
            )
        }
    }
    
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
                // Top Header
                HStack {
                    Text("Progress")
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
                .padding(.top, 60)
                .padding(.bottom, 20)
                
                // Scrollable Content
                ScrollView {
                    VStack(spacing: 24) {
                        // Progress Ring Section
                        ProgressRingView(progress: progressPercentage, days: dataManager.getNoContactDays())
                        
                        // Estimated Date Section
                        EstimatedDateView(date: formattedCompletionDate)
                        
                        // Current Stage Card
                        CurrentStageView(stage: currentStage)
                        
                        // View Recovery Timeline Button
                        Button(action: {
                            showRecoveryTimeline = true
                        }) {
                            HStack {
                                Text("View Recovery Timeline")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(LinearGradient(
                                gradient: Gradient(colors: [
                                    Color(red: 1.0, green: 0.627, blue: 0.557), // #FFA08E
                                    Color(red: 0.945, green: 0.643, blue: 0.427) // #F1A46D
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                            .cornerRadius(16)
                            .shadow(radius: 4)
                        }
                        
                        // Benefits Section
                        BenefitsSectionView()
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 100)
                }
            }
        }
        .sheet(isPresented: $showRecoveryTimeline) {
            RecoveryTimelineView()
        }
        .navigationBarHidden(true)
    }
}

// MARK: - Progress Ring View
struct ProgressRingView: View {
    let progress: Double
    let days: Int
    
    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                // Background circle
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 8)
                    .frame(width: 192, height: 192)
                
                // Progress circle
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(red: 0.647, green: 0.847, blue: 0.694), // #A5D8B1
                                Color(red: 0.482, green: 0.820, blue: 0.800)  // #7BD1CC
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 192, height: 192)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut(duration: 1.0), value: progress)
                
                // Center content
                VStack(spacing: 4) {
                    Text("\(Int(progress * 100))%")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                    
                    Text("Moving On")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.gray)
                }
            }
            
            Text("\(days) days. Every day adds distance. Every step forward is healing in motion.")
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
        }
        .padding(32)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(radius: 2)
    }
}

// MARK: - Estimated Date View
struct EstimatedDateView: View {
    let date: String
    
    var body: some View {
        VStack(spacing: 16) {
            Text("You're on track to move on by:")
                .font(.subheadline)
                .foregroundColor(.gray)
            
            Text(date)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal, 32)
                .padding(.vertical, 16)
                .background(LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.647, green: 0.847, blue: 0.694), // #A5D8B1
                        Color(red: 0.482, green: 0.820, blue: 0.800)  // #7BD1CC
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                ))
                .cornerRadius(25)
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(radius: 2)
    }
}

// MARK: - Current Stage View
struct CurrentStageView: View {
    let stage: RecoveryStage
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: stage.icon)
                .font(.title2)
                .foregroundColor(.white)
                .frame(width: 48, height: 48)
                .background(stage.color)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 8) {
                Text("\(stage.name) • \(stage.daysInStage) days")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                
                Text(stage.description)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .lineLimit(nil)
            }
            
            Spacer()
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(radius: 2)
    }
}

// MARK: - Benefits Section View
struct BenefitsSectionView: View {
    let benefits = [
        Benefit(
            title: "Emotional Healing",
            description: "Time away allows your heart to heal and process emotions naturally",
            icon: "heart.fill",
            color: Color(red: 0.647, green: 0.847, blue: 0.694) // #A5D8B1
        ),
        Benefit(
            title: "Mental Clarity",
            description: "No contact helps clear your mind and gain perspective on the relationship",
            icon: "brain.head.profile",
            color: Color(red: 0.482, green: 0.820, blue: 0.800) // #7BD1CC
        ),
        Benefit(
            title: "Personal Growth",
            description: "Focusing on yourself leads to improvement and self-discovery",
            icon: "leaf.fill",
            color: Color(red: 0.945, green: 0.643, blue: 0.427) // #F1A46D
        ),
        Benefit(
            title: "Healthier Relationships",
            description: "Moving forward creates space for better relationships in your future",
            icon: "person.3.fill",
            color: Color(red: 1.0, green: 0.627, blue: 0.557) // #FFA08E
        ),
        Benefit(
            title: "Inner Peace",
            description: "Letting go brings a sense of calm and emotional balance to your life",
            icon: "leaf.fill",
            color: Color(red: 0.957, green: 0.843, blue: 0.404) // #F4D767
        )
    ]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Benefits of Your Journey")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
            
            VStack(spacing: 20) {
                ForEach(benefits, id: \.title) { benefit in
                    BenefitRowView(benefit: benefit)
                }
            }
        }
        .padding(24)
        .background(Color.white)
        .cornerRadius(24)
        .shadow(radius: 2)
    }
}

// MARK: - Benefit Row View
struct BenefitRowView: View {
    let benefit: Benefit
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: benefit.icon)
                .font(.title3)
                .foregroundColor(.white)
                .frame(width: 40, height: 40)
                .background(benefit.color)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(benefit.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                
                Text(benefit.description)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(nil)
            }
            
            Spacer()
        }
    }
}

// MARK: - Recovery Timeline View (Placeholder)
struct RecoveryTimelineView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24) {
                Text("Recovery Timeline")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(Color(red: 0.122, green: 0.227, blue: 0.278)) // #1F3A47
                
                Text("Chart view coming soon...")
                    .font(.body)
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

// MARK: - Data Models
struct RecoveryStage {
    let name: String
    let description: String
    let daysInStage: Int
    let icon: String
    let color: Color
}

struct Benefit {
    let title: String
    let description: String
    let icon: String
    let color: Color
}

#Preview {
    ProgressView()
        .environmentObject(DataManager.shared)
}
