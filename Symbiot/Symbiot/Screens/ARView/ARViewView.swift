//
//  ARView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI
import CoreData

struct ARViewView: View {
    let onSettingsTap: () -> Void
    
    @StateObject private var viewModel = ARViewModel()
    @Injected private var dataManager: DataManaging
    @State private var symbiot: SymbiotEntity?
    @State private var refreshID = UUID()
    
    @State private var arRestartToken = UUID()

    
    var body: some View {
        NavigationStack {
            VStack {
                //TADY ODKAZ NA ARVIEWCONTAINER
                ZStack {
                    ARViewContainer(viewModel: viewModel)
                        .id("\(arRestartToken)-\(refreshID)")
                        .ignoresSafeArea()

                    VStack {
                        Spacer()
                        VStack(spacing: 12) {
                            Text("Debug")
                            
                            // Animation buttons
                            HStack(spacing: 12) {
                                Button("Wave") {
                                    viewModel.creature?.waveRightHand()
                                }
                                Button("Jump") {
                                    viewModel.creature?.playJumpAnimation()
                                }
                                Button("Reset") {
                                    viewModel.creature = nil
                                    arRestartToken = UUID()
                                }
                            }
                            
                            Divider()
                            
                            // Stat increase buttons
                            Text("Stats")
                                .font(.caption)
                            HStack(spacing: 12) {
                                Button("+Hunger") {
                                    increaseStat(.hunger, amount: 50)
                                }
                                Button("+Energy") {
                                    increaseStat(.energy, amount: 50)
                                }
                                Button("+Happiness") {
                                    increaseStat(.happiness, amount: 50)
                                }
                                Button("+Clean") {
                                    increaseStat(.cleanliness, amount: 50)
                                }
                            }
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(14)
                        .padding()
                    }
                }
            }
            //.navigationTitle("Symbiot AR")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Settings") {
                        onSettingsTap()
                    }
                }
            }
            .onAppear {
                loadSymbiot()
            }
        }
    }
    
    private func loadSymbiot() {
        symbiot = dataManager.fetchSymbiot()
    }
    
    private func increaseStat(_ stat: StatType, amount: Double) {
        guard let currentSymbiot = symbiot else { return }
        
        guard let state = currentSymbiot.state else { return }
        
        let newValue: Double
        switch stat {
        case .hunger:
            newValue = min(100.0, state.currentHunger + amount)
            dataManager.updateSymbiotStats(
                currentSymbiot,
                hunger: newValue,
                energy: nil,
                happiness: nil,
                cleanliness: nil
            )
        case .energy:
            newValue = min(100.0, state.currentEnergy + amount)
            dataManager.updateSymbiotStats(
                currentSymbiot,
                hunger: nil,
                energy: newValue,
                happiness: nil,
                cleanliness: nil
            )
        case .happiness:
            newValue = min(100.0, state.currentHappiness + amount)
            dataManager.updateSymbiotStats(
                currentSymbiot,
                hunger: nil,
                energy: nil,
                happiness: newValue,
                cleanliness: nil
            )
        case .cleanliness:
            newValue = min(100.0, state.currentCleanliness + amount)
            dataManager.updateSymbiotStats(
                currentSymbiot,
                hunger: nil,
                energy: nil,
                happiness: nil,
                cleanliness: newValue
            )
        }
        
        // Refresh the object in context
        dataManager.context.refresh(currentSymbiot, mergeChanges: true)
        if let state = currentSymbiot.state {
            dataManager.context.refresh(state, mergeChanges: true)
        }
        dataManager.context.processPendingChanges()
        
        // Force view refresh by updating refreshID and reloading symbiot
        refreshID = UUID()
        symbiot = dataManager.fetchSymbiot()
    }
    
    private enum StatType {
        case hunger, energy, happiness, cleanliness
    }
}

#Preview {
    ARViewView(onSettingsTap: { })
}
