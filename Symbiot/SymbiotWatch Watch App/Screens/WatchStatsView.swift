//
//  WatchStatsView.swift
//  Symbiot
//
//  Created by Jakub Harašta on 22.01.2026.
//

import SwiftUI
import CoreData

struct WatchStatsView: View {
    private var dataManager: DataManaging {
        DIContainer.shared.resolve()
    }
    private var phoneConnector: PhoneConnecting {
        DIContainer.shared.resolve()
    }
    
    @State private var symbiot: SymbiotEntity?
    @State private var refreshTimer: Timer?
    
    var body: some View {
        ZStack {
            Colors.background.ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Stats")
                    .font(.caption2.bold())
                    .foregroundColor(Colors.Contrast.gray200)
                
                if let state = symbiot?.state {
                    statItem(icon: "fork.knife", name: "Hunger", value: state.currentHunger / 100.0, color: Colors.Stats.hunger)
                    statItem(icon: "bolt.fill", name: "Energy", value: state.currentEnergy / 100.0, color: Colors.Stats.energy)
                    statItem(icon: "heart.fill", name: "Happiness", value: state.currentHappiness / 100.0, color: Colors.Stats.happiness)
                    statItem(icon: "drop.fill", name: "Cleanliness", value: state.currentCleanliness / 100.0, color: Colors.Stats.cleanliness)
                } else {
                    // Fallback to default values if no symbiot loaded
                    statItem(icon: "fork.knife", name: "Hunger", value: 0.4, color: Colors.Stats.hunger)
                    statItem(icon: "bolt.fill", name: "Energy", value: 0.2, color: Colors.Stats.energy)
                    statItem(icon: "heart.fill", name: "Happiness", value: 0.8, color: Colors.Stats.happiness)
                    statItem(icon: "drop.fill", name: "Cleanliness", value: 0.6, color: Colors.Stats.cleanliness)
                }
                
                Spacer()
            }
            .padding(.horizontal)
        }
        .onAppear {
            loadSymbiot()
            // Request current stats from iPhone when view appears
            phoneConnector.requestStats()
            // Refresh stats every 1 second to show updates faster
            refreshTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                loadSymbiot()
            }
        }
        .onDisappear {
            refreshTimer?.invalidate()
            refreshTimer = nil
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("WatchStatsUpdated"))) { _ in
            print("WatchStatsView: Received stats update notification, reloading...")
            // Force immediate reload - refresh context first to get latest data
            DispatchQueue.main.async {
                self.loadSymbiot()
            }
        }
    }
    
    private func loadSymbiot() {
        // Refresh context to get latest changes
        dataManager.context.refreshAllObjects()
        symbiot = dataManager.fetchSymbiot()
    }

    private func statItem(icon: String, name: String, value: Double, color: Color) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(Colors.Contrast.gray200)
                .frame(width: 20)
                .padding(.trailing)
            VStack(alignment: .leading, spacing: 2) {
                Text(name).font(.system(size: 10)).foregroundColor(Colors.Contrast.gray200)
                ProgressView(value: value)
                    .tint(color)
            }
        }
        
    }
}

#Preview {
    WatchStatsView()
}
