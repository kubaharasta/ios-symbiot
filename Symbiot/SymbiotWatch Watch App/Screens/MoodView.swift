//
//  MoodView.swift
//  Symbiot
//
//  Created by Jakub Harašta on 22.01.2026.
//

import SwiftUI
import CoreData

struct MoodView: View {
    private var dataManager: DataManaging {
        DIContainer.shared.resolve()
    }
    
    @State private var symbiot: SymbiotEntity?
    @State private var refreshTimer: Timer?
    
    private var overallSatisfaction: Double {
        guard let state = symbiot?.state else { return 0.5 }
        
        // Calculate average of all stats (0-100 scale, convert to 0-1)
        let average = (state.currentHunger + state.currentEnergy + state.currentHappiness + state.currentCleanliness) / 4.0
        return average / 100.0
    }
    
    private var mood: String {
        let satisfaction = overallSatisfaction
        
        switch satisfaction {
        case 0.8...1.0:
            return "Very Happy"
        case 0.6..<0.8:
            return "Happy"
        case 0.4..<0.6:
            return "Neutral"
        case 0.2..<0.4:
            return "Sad"
        default:
            return "Very Sad"
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Overall satisfaction")
                    .font(.caption2.bold())
                    .foregroundColor(Colors.Contrast.gray200)
                
                ProgressView(value: overallSatisfaction)
                    .tint(Colors.primary)
            }
            .padding(.horizontal)

            Spacer(minLength: 0)

            // Symbiot icon
            Image(systemName: "teddybear.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 90, height: 90)
                .foregroundStyle(Colors.primary)
                .shadow(color: Colors.primary.opacity(0.6), radius: 15)
            
            Spacer(minLength: 0)
            
            // Mood based on overall satisfaction
            Text(mood)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Colors.primary)
        }
        .padding(.bottom, 5)
        .onAppear {
            loadSymbiot()
            // Refresh every 1 second to match stats view
            refreshTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                loadSymbiot()
            }
        }
        .onDisappear {
            refreshTimer?.invalidate()
            refreshTimer = nil
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("WatchStatsUpdated"))) { _ in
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
}

#Preview {
    MoodView()
}
