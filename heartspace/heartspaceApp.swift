//
//  heartspaceApp.swift
//  heartspace
//
//  Created by Jacob on 30/08/2025.
//

import SwiftUI

@main
struct heartspaceApp: App {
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
