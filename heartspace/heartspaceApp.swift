//
//  HeartspaceApp.swift
//  Heartspace
//
//  Created by Jacob on 30/08/2025.
//

import SwiftUI

@main
struct HeartspaceApp: App {
    let persistenceController = PersistenceController.shared
    @StateObject private var dataManager = DataManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .environmentObject(dataManager)
        }
    }
}
