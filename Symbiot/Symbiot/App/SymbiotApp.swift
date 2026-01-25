//
//  SymbiotApp.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI

@main
struct SymbiotApp: App {
    @Injected private var dataManager: DataManaging
    
    #if os(iOS)
    @Injected private var notificationManager: NotificationManaging
    #endif
    
    init() {
        _ = DIContainer.shared
        ensureSymbiotExists()
        requestNotificationPermissions()
    }
    
    private func ensureSymbiotExists() {
        if let symbiot = dataManager.fetchSymbiot() {
            ColorSchemeManager.shared.updateSymbiotColor(
                symbiot: symbiot,
                dataManager: dataManager,
                animated: false
            )
        } else {
            _ = dataManager.createSymbiot(name: nil)
            print("Created initial Symbiot")
        }
    }
    
    #if os(iOS)
    private func requestNotificationPermissions() {
        Task {
            _ = await notificationManager.requestAuthorization()
        }
    }
    #endif
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
                .environment(SymbiotViewModel(dataManager: dataManager))
                #if os(iOS)
                .environmentObject(ObservableColors.shared)
                #endif
        }
    }
}
