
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
    private func loadData() {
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
        
        // Create default settings if none exist
        if appSettings == nil {
            createDefaultSettings()
        }
        
        // Load Journal Entries
        loadJournalEntries()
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
}
