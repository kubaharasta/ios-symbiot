//
//  WatchActionsView.swift
//  Symbiot
//
//  Created by Jakub Harašta on 22.01.2026.
//

import SwiftUI
import WatchConnectivity
import WatchKit
import CoreData

struct WatchActionsView: View {
    // Resolve the phone connector as a computed property to ensure it's always fresh
    private var phoneConnector: PhoneConnecting {
        DIContainer.shared.resolve()
    }
    
    private var dataManager: DataManaging {
        DIContainer.shared.resolve()
    }
    
    @AppStorage("watchHapticsEnabled") private var hapticsEnabled = true
    
    var body: some View {
        ZStack {
            Colors.background.ignoresSafeArea()
            VStack(spacing: 10) {
                HStack {
                    Text("Actions")
                        .font(.caption2.bold())
                        .foregroundColor(Colors.Contrast.gray200)
                    Spacer()
                }
                
                HStack(spacing: 30) {
                    Button {
                        sendAction("feed")
                    } label: {
                    actionCircle(icon: "fork.knife", label: "Feed", color: Colors.Stats.hunger)
                    }
                    .buttonStyle(.plain)
                    
                    Button {
                        sendAction("play")
                    } label: {
                    actionCircle(icon: "figure.australian.football", label: "Play", color: Colors.Stats.energy)
                    }
                    .buttonStyle(.plain)
                }
                HStack(spacing: 30) {
                    Button {
                        sendAction("pet")
                    } label: {
                    actionCircle(icon: "hand.raised.fill", label: "Pet", color: Colors.Stats.happiness)
                    }
                    .buttonStyle(.plain)
                    
                    Button {
                        sendAction("wash")
                    } label: {
                    actionCircle(icon: "drop.fill", label: "Wash", color: Colors.Stats.cleanliness)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    func actionCircle(icon: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            ZStack {
                Circle().fill(color.opacity(0.2))
                Circle().stroke(color, lineWidth: 1.5)
                Image(systemName: icon).foregroundColor(color)
                    .font(.system(size: 24))
                    .frame(width: 30)
            }
            .frame(width: 60, height: 60)
            .shadow(color: color, radius: 8)
            
            Text(label).font(.system(size: 10)).foregroundColor(Colors.Contrast.gray200)
        }
    }
    
    private func sendAction(_ action: String) {
        print("WatchActionsView: Button tapped for action '\(action)'")
        
        // Play haptic feedback if enabled
        if hapticsEnabled {
            WKInterfaceDevice.current().play(.click)
        }
        
        // Optimistically update stats immediately for instant feedback
        updateStatsOptimistically(action: action)
        
        // Send action to iPhone (which will send back the real updated stats)
        phoneConnector.sendAction(action)
    }
    
    private func updateStatsOptimistically(action: String) {
        guard let symbiot = dataManager.fetchSymbiot(),
              let state = symbiot.state else {
            return
        }
        
        var newHunger: Double? = nil
        var newHappiness: Double? = nil
        var newCleanliness: Double? = nil
        
        switch action {
        case "feed":
            newHunger = min(100.0, state.currentHunger + 20.0)
        case "play":
            newHappiness = min(100.0, state.currentHappiness + 15.0)
        case "pet":
            newHappiness = min(100.0, state.currentHappiness + 10.0)
        case "wash":
            newCleanliness = min(100.0, state.currentCleanliness + 20.0)
        default:
            return
        }
        
        // Update stats optimistically
        dataManager.updateSymbiotStats(
            symbiot,
            hunger: newHunger,
            energy: nil,
            happiness: newHappiness,
            cleanliness: newCleanliness
        )
        dataManager.saveSymbiot(symbiot)
        
        // Refresh the CoreData context to ensure changes are visible
        dataManager.context.refreshAllObjects()
        
        // Immediately notify UI to refresh on main thread
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: NSNotification.Name("WatchStatsUpdated"), object: nil)
            print("WatchActionsView: Optimistically updated stats for action '\(action)'")
        }
    }
}

#Preview {
    WatchActionsView()
}
