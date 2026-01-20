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
        if dataManager.fetchSymbiot() == nil {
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
