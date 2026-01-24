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
    
    @StateObject private var arViewModel = ARViewModel()
    @Environment(SymbiotViewModel.self) private var symbiotViewModel
    @Injected private var dataManager: DataManaging
    @State private var symbiot: SymbiotEntity?
    @State private var refreshID = UUID()
    
    @State private var arRestartToken = UUID()

    
    var body: some View {
        NavigationStack {
            VStack {
                //TADY ODKAZ NA ARVIEWCONTAINER
                ZStack {
                    ARViewContainer(viewModel: arViewModel)
                        .id("\(arRestartToken)-\(refreshID)")
                        .ignoresSafeArea()

                    VStack {
                        Spacer()
                        VStack(spacing: 12) {
                            Text("Debug")
                            
                            // Animation buttons
                            HStack(spacing: 12) {
                                Button("Wave") {
                                    arViewModel.creature?.waveRightHand()
                                }
                                Button("Jump") {
                                    arViewModel.creature?.playJumpAnimation()
                                }
                                Button("Reset") {
                                    arViewModel.creature = nil
                                    arRestartToken = UUID()
                                }
                            }
                            
                            Divider()
                            
                            // Stat increase buttons
                            Text("Stats")
                                .font(.caption)
                            HStack(spacing: 12) {
                                Button("Drop food") {
                                    arViewModel.clearApples()
                                    arViewModel.spawnApples()
                                    
                                }
                                Button("Play") {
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
                symbiotViewModel.startHeartbeat()

                // ✅ propojení AR → staty
                arViewModel.onApplePicked = {
                    increaseStatNoRefresh(.hunger, amount: 15)
                }
            }
            .onDisappear {
                symbiotViewModel.stopHeartbeat()
                symbiotViewModel.saveToDatabase()
            }
        }
    }
    
    private func loadSymbiot() {
        symbiot = dataManager.fetchSymbiot()
        symbiotViewModel.loadFromDatabase()
    }
    
    private func increaseStat(_ stat: SymbiotViewModel.StatType, amount: Double) {
        symbiotViewModel.updateStat(stat, amount: amount)
        refreshID = UUID() // Trigger AR view color update
    }
    private func increaseStatNoRefresh(_ stat: SymbiotViewModel.StatType, amount: Double) {
        symbiotViewModel.updateStat(stat, amount: amount)
    }
}

#Preview {
    ARViewView(onSettingsTap: { })
}
