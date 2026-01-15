//
//  ContentView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Injected private var dataManager: DataManaging
    @State private var symbiot: SymbiotEntity?
    @State private var message: String = ""
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Core Data Test")
                .font(.title)
                .bold()
            
            if let symbiot = symbiot {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Symbiot Found!")
                        .foregroundColor(.green)
                    
                    Text("ID: \(symbiot.id?.uuidString ?? "no id")")
                        .font(.caption)
                    
                    if let state = symbiot.state {
                        Text("Hunger: \(Int(state.currentHunger))")
                        Text("Energy: \(Int(state.currentEnergy))")
                        Text("Happiness: \(Int(state.currentHappiness))")
                        Text("Cleanliness: \(Int(state.currentCleanliness))")
                    }
                    
                    if let appearance = symbiot.appearance {
                        Text("Environment: \(EnvironmentType(rawValue: appearance.currentEnvironmentType)?.name ?? "Unknown")")
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(10)
                
                Button("Update Stats (+10)") {
                    guard let state = symbiot.state else { return }
                    let currentHunger = state.currentHunger
                    let currentEnergy = state.currentEnergy
                    let currentHappiness = state.currentHappiness
                    let currentCleanliness = state.currentCleanliness
                    
                    let newHunger = min(100.0, (currentHunger + 10))
                    let newEnergy = min(100.0, (currentEnergy + 10))
                    let newHappiness = min(100.0, (currentHappiness + 10))
                    let newCleanliness = min(100.0, (currentCleanliness + 10))
                    
                    print("Before update - Hunger: \(currentHunger), Energy: \(currentEnergy), Happiness: \(currentHappiness), Cleanliness: \(currentCleanliness)")
                    
                    dataManager.updateSymbiotStats(
                        symbiot,
                        hunger: newHunger,
                        energy: newEnergy,
                        happiness: newHappiness,
                        cleanliness: newCleanliness
                    )
                    
                    // Force save and refresh
                    dataManager.context.processPendingChanges()
                    
                    // Reload to get fresh data
                    loadSymbiot()
                    
                    // Check reloaded symbiot from state property (might be nil after reload)
                    if let reloaded = self.symbiot {
                        print("After reload - Hunger: \(reloaded.state?.currentHunger ?? 0), Energy: \(reloaded.state?.currentEnergy ?? 0), Happiness: \(reloaded.state?.currentHappiness ?? 0), Cleanliness: \(reloaded.state?.currentCleanliness ?? 0)")
                        message = "All stats updated! +10 to each"
                    } else {
                        print("After reload - Symbiot is nil")
                        message = "Stats updated but failed to reload"
                    }
                }
                .buttonStyle(.borderedProminent)
                
            } else {
                Text("No Symbiot Found")
                    .foregroundColor(.red)
            }
            
            if !message.isEmpty {
                Text(message)
                    .foregroundColor(.blue)
                    .padding()
            }
        }
        .padding()
        .onAppear {
            loadSymbiot()
        }
    }
    
    private func loadSymbiot() {
        // Refresh context first to clear any stale data
        if let existing = symbiot {
            dataManager.context.refresh(existing, mergeChanges: false)
        }
        
        // Fetch fresh copy
        symbiot = dataManager.fetchSymbiot()
        
        // Refresh the fetched object to ensure we have latest values
        if let fetched = symbiot {
            dataManager.context.refresh(fetched, mergeChanges: true)
        }
        
        message = symbiot != nil ? "Loaded successfully" : "No symbiot found"
    }
}

#Preview {
    ContentView()
}
