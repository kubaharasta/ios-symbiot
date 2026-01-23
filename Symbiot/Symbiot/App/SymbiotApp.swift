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
    
    init() {
        _ = DIContainer.shared
        ensureSymbiotExists()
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
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}
