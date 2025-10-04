
//
//  DataManager.swift
//  heartspace
//
//  Created by Jacob on 30/08/2025.
//

import Foundation
import CoreData
import SwiftUI

class DataManager: ObservableObject {
    static let shared = DataManager()
    
    @Published var profile: Profile?
    @Published var noContact: NoContact?
    @Published var appSettings: AppSettings?
    @Published var journalEntries: [JournalEntry] = []
    @Published var kickListItems: [KickListItem] = []
    @Published var milestones: [Milestone] = []
    @Published var chatMessages: [ChatMessage] = []
    
    private let persistenceController = PersistenceController.shared
    
    private init() {
        loadData()
    }
    
    // MARK: - Profile Management (D-001)
    func createProfile(nickname: String?, breakupDate: Date?) {
        let context = persistenceController.container.viewContext
        
        // Delete existing profile if any
        if let existingProfile = profile {
            context.delete(existingProfile)
        }
        
        let newProfile = Profile(context: context)
        newProfile.nickname = nickname
        newProfile.breakupDate = breakupDate
        
        saveContext()
        loadData()
    }
    
    func updateProfile(nickname: String?, breakupDate: Date?) {
        guard let profile = profile else {
            createProfile(nickname: nickname, breakupDate: breakupDate)
            return
        }
        
        profile.nickname = nickname
        profile.breakupDate = breakupDate
        
        saveContext()
    }
    
    // MARK: - No Contact Management (D-002)
    func createNoContact(startDate: Date) {
        let context = persistenceController.container.viewContext
        
        // Delete existing no contact if any
        if let existingNoContact = noContact {
            context.delete(existingNoContact)
        }
        
        let newNoContact = NoContact(context: context)
        newNoContact.startDate = startDate
        newNoContact.lastContactTime = startDate
        newNoContact.currentStreakDays = 0
        newNoContact.totalResets = 0
        
        saveContext()
        loadData()
    }
    
    func resetNoContact() {
        guard let noContact = noContact else { return }
        
        noContact.totalResets += 1
        noContact.startDate = Date()
        noContact.lastContactTime = Date()
        noContact.currentStreakDays = 0
        
        saveContext()
        loadData()
    }
    
    func updateNoContactStreak() {
        guard let noContact = noContact,
              let startDate = noContact.startDate else { return }
        
        let currentDate = Date()
        let calendar = Calendar.current
        
        // Calculate days since start
        let components = calendar.dateComponents([.day], from: startDate, to: currentDate)
        let days = components.day ?? 0
        
        noContact.currentStreakDays = Int32(days)
        
        saveContext()
        
        // Check and unlock milestones
        checkAndUnlockMilestones()
        
        loadData()
    }
    
    // MARK: - Daily Pledges Management (D-008)
    func getTodaysPledge() -> String {
        let pledges = [
            "Today I choose to focus on my own growth and healing.",
            "I am worthy of love and respect, starting with from myself.",
            "Every day I'm getting stronger and more resilient.",
            "I choose to let go of what no longer serves me.",
            "My future is bright and full of possibilities.",
            "I am healing at my own pace, and that's perfect.",
            "Today I will be kind to myself and others.",
            "I am building a life I love, one day at a time.",
            "My heart is healing, and I'm proud of my progress.",
            "I choose peace and positivity over dwelling on the past."
        ]
        
        // Use date to get consistent pledge for the day
        let calendar = Calendar.current
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return pledges[dayOfYear % pledges.count]
    }
    
    func markPledgeCompleted() {
        let context = persistenceController.container.viewContext
        
        // Check if today's pledge already exists
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        let request: NSFetchRequest<DailyPledge> = DailyPledge.fetchRequest()
        request.predicate = NSPredicate(format: "date >= %@ AND date < %@", startOfDay as NSDate, endOfDay as NSDate)
        request.fetchLimit = 1
        
        do {
            let existingPledges = try context.fetch(request)
            if let existingPledge = existingPledges.first {
                existingPledge.isCompleted = true
            } else {
                let newPledge = DailyPledge(context: context)
                newPledge.date = Date()
                newPledge.pledgeText = getTodaysPledge()
                newPledge.isCompleted = true
            }
            saveContext()
        } catch {
            print("Error marking pledge completed: \(error)")
        }
    }
    
    func isPledgeCompletedToday() -> Bool {
        let context = persistenceController.container.viewContext
        
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        let request: NSFetchRequest<DailyPledge> = DailyPledge.fetchRequest()
        request.predicate = NSPredicate(format: "date >= %@ AND date < %@", startOfDay as NSDate, endOfDay as NSDate)
        request.fetchLimit = 1
        
        do {
            let existingPledges = try context.fetch(request)
            return existingPledges.first?.isCompleted ?? false
        } catch {
            print("Error checking pledge completion: \(error)")
            return false
        }
    }
    
    // MARK: - App Settings Management (D-010)
    func createDefaultSettings() {
        let context = persistenceController.container.viewContext
        
        // Delete existing settings if any
        if let existingSettings = appSettings {
            context.delete(existingSettings)
        }
        
        let newSettings = AppSettings(context: context)
        newSettings.notificationsEnabled = true
        newSettings.dailyPledgeReminderEnabled = true
        
        // Set default reminder time to 9:00 AM
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: Date())
        components.hour = 9
        components.minute = 0
        newSettings.dailyPledgeReminderTime = calendar.date(from: components)
        
        saveContext()
        loadData()
    }
    
    func updateSettings(notificationsEnabled: Bool, dailyPledgeReminderEnabled: Bool, reminderTime: Date) {
        if appSettings == nil {
            createDefaultSettings()
        }
        
        guard let settings = appSettings else { return }
        
        settings.notificationsEnabled = notificationsEnabled
        settings.dailyPledgeReminderEnabled = dailyPledgeReminderEnabled
        settings.dailyPledgeReminderTime = reminderTime
        
        saveContext()
    }
    
    // MARK: - Journal Management (D-005)
    func createJournalEntry(content: String, tags: String? = nil) {
        let context = persistenceController.container.viewContext
        
        let newEntry = JournalEntry(context: context)
        newEntry.content = content
        newEntry.createdDate = Date()
        newEntry.lastEditedDate = Date()
        newEntry.tags = tags
        
        saveContext()
        loadJournalEntries()
    }
    
    func updateJournalEntry(_ entry: JournalEntry, content: String, tags: String? = nil) {
        entry.content = content
        entry.lastEditedDate = Date()
        entry.tags = tags
        
        saveContext()
        loadJournalEntries()
    }
    
    func deleteJournalEntry(_ entry: JournalEntry) {
        let context = persistenceController.container.viewContext
        context.delete(entry)
        
        saveContext()
        loadJournalEntries()
    }
    
    func clearAllJournalEntries() {
        let context = persistenceController.container.viewContext
        
        let request: NSFetchRequest<NSFetchRequestResult> = JournalEntry.fetchRequest()
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        
        do {
            try context.execute(deleteRequest)
            saveContext()
            loadJournalEntries()
        } catch {
            print("Error clearing journal entries: \(error)")
        }
    }
    
    func searchJournalEntries(query: String) -> [JournalEntry] {
        if query.isEmpty {
            return journalEntries
        }
        
        return journalEntries.filter { entry in
            guard let content = entry.content else { return false }
            return content.localizedCaseInsensitiveContains(query)
        }
    }
    
    private func loadJournalEntries() {
        let context = persistenceController.container.viewContext
        
        let request: NSFetchRequest<JournalEntry> = JournalEntry.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \JournalEntry.createdDate, ascending: false)]
        
        do {
            journalEntries = try context.fetch(request)
        } catch {
            print("Error loading journal entries: \(error)")
            journalEntries = []
        }
    }
    
    // MARK: - Milestone Management (D-003)
    func createDefaultMilestones() {
        let context = persistenceController.container.viewContext
        
        // Check if milestones already exist
        let milestoneRequest: NSFetchRequest<Milestone> = Milestone.fetchRequest()
        do {
            let existingMilestones = try context.fetch(milestoneRequest)
            if !existingMilestones.isEmpty { return }
        } catch {
            print("Error checking existing milestones: \(error)")
            return
        }
        
        let milestoneData = [
            (title: "First Week", daysRequired: 7, icon: "1.circle.fill"),
            (title: "Two Weeks", daysRequired: 14, icon: "2.circle.fill"),
            (title: "One Month", daysRequired: 30, icon: "3.circle.fill"),
            (title: "Two Months", daysRequired: 60, icon: "4.circle.fill"),
            (title: "Three Months", daysRequired: 90, icon: "5.circle.fill"),
            (title: "Half Year", daysRequired: 180, icon: "6.circle.fill"),
            (title: "Full Year", daysRequired: 365, icon: "star.fill")
        ]
        
        for data in milestoneData {
            let milestone = Milestone(context: context)
            milestone.title = data.title
            milestone.daysRequired = Int32(data.daysRequired)
            milestone.icon = data.icon
            milestone.isUnlocked = false
            milestone.unlockDate = nil
        }
        
        saveContext()
    }
    
    func checkAndUnlockMilestones() {
        let currentDays = getNoContactDays()
        let context = persistenceController.container.viewContext
        
        let milestoneRequest: NSFetchRequest<Milestone> = Milestone.fetchRequest()
        milestoneRequest.predicate = NSPredicate(format: "isUnlocked == NO AND daysRequired <= %d", currentDays)
        
        do {
            let milestonesToUnlock = try context.fetch(milestoneRequest)
            for milestone in milestonesToUnlock {
                milestone.isUnlocked = true
                milestone.unlockDate = Date()
            }
            
            if !milestonesToUnlock.isEmpty {
                saveContext()
                // Could add haptic feedback here
            }
        } catch {
            print("Error checking milestones: \(error)")
        }
    }
    
    func getUnlockedMilestones() -> [Milestone] {
        let context = persistenceController.container.viewContext
        let milestoneRequest: NSFetchRequest<Milestone> = Milestone.fetchRequest()
        milestoneRequest.predicate = NSPredicate(format: "isUnlocked == YES")
        milestoneRequest.sortDescriptors = [NSSortDescriptor(keyPath: \Milestone.daysRequired, ascending: true)]
        
        do {
            return try context.fetch(milestoneRequest)
        } catch {
            print("Error fetching unlocked milestones: \(error)")
            return []
        }
    }
    
    func getAllMilestones() -> [Milestone] {
        let context = persistenceController.container.viewContext
        let milestoneRequest: NSFetchRequest<Milestone> = Milestone.fetchRequest()
        milestoneRequest.sortDescriptors = [NSSortDescriptor(keyPath: \Milestone.daysRequired, ascending: true)]
        
        do {
            return try context.fetch(milestoneRequest)
        } catch {
            print("Error fetching all milestones: \(error)")
            return []
        }
    }
    
    private func loadMilestones() {
        milestones = getAllMilestones()
    }
    
    // MARK: - Helper Methods
    func getNoContactDuration() -> TimeInterval {
        guard let noContact = noContact,
              let startDate = noContact.startDate else { return 0 }
        
        return Date().timeIntervalSince(startDate)
    }
    
    func getNoContactDays() -> Int {
        return Int(getNoContactDuration() / (24 * 60 * 60))
    }
    
    func getNoContactHours() -> Int {
        let duration = getNoContactDuration()
        let days = Int(duration / (24 * 60 * 60))
        let remainingSeconds = duration - Double(days * 24 * 60 * 60)
        return Int(remainingSeconds / (60 * 60))
    }
    
    func getNoContactMinutes() -> Int {
        let duration = getNoContactDuration()
        let days = Int(duration / (24 * 60 * 60))
        let hours = Int((duration - Double(days * 24 * 60 * 60)) / (60 * 60))
        let remainingSeconds = duration - Double(days * 24 * 60 * 60) - Double(hours * 60 * 60)
        return Int(remainingSeconds / 60)
    }
    
    func getNoContactSeconds() -> Int {
        let duration = getNoContactDuration()
        let days = Int(duration / (24 * 60 * 60))
        let hours = Int((duration - Double(days * 24 * 60 * 60)) / (60 * 60))
        let minutes = Int((duration - Double(days * 24 * 60 * 60) - Double(hours * 60 * 60)) / 60)
        let remainingSeconds = duration - Double(days * 24 * 60 * 60) - Double(hours * 60 * 60) - Double(minutes * 60)
        return Int(remainingSeconds)
    }
    
    // MARK: - Private Methods
    func loadData() {
        let context = persistenceController.container.viewContext
        
        // Load Profile
        let profileRequest: NSFetchRequest<Profile> = Profile.fetchRequest()
        profileRequest.fetchLimit = 1
        
        do {
            let profiles = try context.fetch(profileRequest)
            profile = profiles.first
        } catch {
            print("Error loading profile: \(error)")
        }
        
        // Load NoContact
        let noContactRequest: NSFetchRequest<NoContact> = NoContact.fetchRequest()
        noContactRequest.fetchLimit = 1
        
        do {
            let noContacts = try context.fetch(noContactRequest)
            noContact = noContacts.first
        } catch {
            print("Error loading no contact: \(error)")
        }
        
        // Load AppSettings
        let settingsRequest: NSFetchRequest<AppSettings> = AppSettings.fetchRequest()
        settingsRequest.fetchLimit = 1
        
        do {
            let settings = try context.fetch(settingsRequest)
            appSettings = settings.first
        } catch {
            print("Error loading app settings: \(error)")
        }
        
        // Create default noContact if none exists
        if noContact == nil {
            createNoContact(startDate: Date())
        }

        // Create default settings if none exist
        if appSettings == nil {
            createDefaultSettings()
        }

        // Load Journal Entries
        loadJournalEntries()
        
        // Load Milestones
        loadMilestones()
        
        // Create default milestones if none exist
        if milestones.isEmpty {
            createDefaultMilestones()
            loadMilestones()
        }
        
        // Load Chat Messages
        loadChatMessages()
        
        // Create welcome message if no chat history exists
        if chatMessages.isEmpty {
            createWelcomeMessage()
        }
    }
    
    private func saveContext() {
        let context = persistenceController.container.viewContext
        
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                print("Error saving context: \(nsError), \(nsError.userInfo)")
            }
        }
    }
    
    // MARK: - Chat Management (D-010)
    func loadChatMessages() {
        let context = persistenceController.container.viewContext
        let chatRequest: NSFetchRequest<ChatMessage> = ChatMessage.fetchRequest()
        chatRequest.sortDescriptors = [NSSortDescriptor(keyPath: \ChatMessage.timestamp, ascending: true)]
        
        do {
            chatMessages = try context.fetch(chatRequest)
        } catch {
            print("Error fetching chat messages: \(error)")
            chatMessages = []
        }
    }
    
    func createWelcomeMessage() {
        let context = persistenceController.container.viewContext
        let welcomeMessage = ChatMessage(context: context)
        welcomeMessage.content = "Hi! I'm here to support you on your healing journey. How are you feeling today?"
        welcomeMessage.isFromUser = false
        welcomeMessage.timestamp = Date()
        
        saveContext()
        loadChatMessages()
    }
    
    func addUserMessage(_ content: String) {
        let context = persistenceController.container.viewContext
        let userMessage = ChatMessage(context: context)
        userMessage.content = content
        userMessage.isFromUser = true
        userMessage.timestamp = Date()
        
        saveContext()
        loadChatMessages()
        
        // Generate AI response after a short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.generateAIResponse(to: content)
        }
    }
    
    func generateAIResponse(to userMessage: String) {
        let context = persistenceController.container.viewContext
        let aiMessage = ChatMessage(context: context)
        
        // Simple AI responses based on keywords
        let response = generateResponseForMessage(userMessage)
        aiMessage.content = response
        aiMessage.isFromUser = false
        aiMessage.timestamp = Date()
        
        saveContext()
        loadChatMessages()
    }
    
    private func generateResponseForMessage(_ message: String) -> String {
        let lowercased = message.lowercased()
        
        if lowercased.contains("sad") || lowercased.contains("depressed") || lowercased.contains("down") {
            return "I'm sorry you're feeling this way. It's completely normal to feel sad during a breakup. Remember, healing isn't linear - it's okay to have bad days. What's one small thing you could do today to take care of yourself?"
        } else if lowercased.contains("angry") || lowercased.contains("mad") || lowercased.contains("furious") {
            return "Your anger is valid and it's okay to feel it. Anger often masks deeper feelings like hurt or disappointment. Try to acknowledge your feelings without judgment. Have you tried writing down what you're angry about?"
        } else if lowercased.contains("miss") || lowercased.contains("lonely") || lowercased.contains("alone") {
            return "Missing someone is natural, even when you know the relationship wasn't right. Loneliness can be really hard. Remember that being alone doesn't mean you're not worthy of love. What activities used to bring you joy before the relationship?"
        } else if lowercased.contains("miss") || lowercased.contains("lonely") || lowercased.contains("alone") {
            return "Missing someone is natural, even when you know the relationship wasn't right. Loneliness can be really hard. Remember that being alone doesn't mean you're not worthy of love. What activities used to bring you joy before the relationship?"
        } else if lowercased.contains("contact") || lowercased.contains("text") || lowercased.contains("call") {
            return "The urge to reach out is strong, I know. But remember why you started this journey. Every day of no contact is a step toward healing. You're stronger than you think. What would you tell a friend in your situation?"
        } else if lowercased.contains("progress") || lowercased.contains("better") || lowercased.contains("healing") {
            return "That's wonderful to hear! Healing takes time and you're doing great. Celebrate these small victories - they add up. What do you think has helped you the most so far?"
        } else if lowercased.contains("help") || lowercased.contains("advice") || lowercased.contains("what") {
            return "I'm here to listen and support you. Sometimes just talking about what's on your mind can help. What's been the hardest part of your day?"
        } else {
            return "Thank you for sharing that with me. I'm here to listen and support you. How are you really feeling right now?"
        }
    }
    
    func clearChatHistory() {
        let context = persistenceController.container.viewContext
        let chatRequest: NSFetchRequest<ChatMessage> = ChatMessage.fetchRequest()
        
        do {
            let messages = try context.fetch(chatRequest)
            for message in messages {
                context.delete(message)
            }
            saveContext()
            loadChatMessages()
            createWelcomeMessage()
        } catch {
            print("Error clearing chat history: \(error)")
        }
    }
}
