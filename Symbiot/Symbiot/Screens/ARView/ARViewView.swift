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
    @State private var fetchedBallsCount = 0

    @StateObject private var arViewModel = ARViewModel()
    @Environment(SymbiotViewModel.self) private var symbiotViewModel
    @Injected private var dataManager: DataManaging
    @State private var symbiot: SymbiotEntity?
    @State private var refreshID = UUID()
    
    @State private var arRestartToken = UUID()
    
    @State private var symbiotStatsRefreshID = UUID()
    
    @State private var addedFood = 0
    @State private var addedClean = 0
    @State private var addedEnergy = 0
    @State private var addedMood = 0

    
    var body: some View {
        NavigationStack {
            VStack {
                //TADY ODKAZ NA ARVIEWCONTAINER
                ZStack {
                    ARViewContainer(viewModel: arViewModel)
                        .id("\(arRestartToken)-\(refreshID)")
                        .ignoresSafeArea()

                    VStack {
                        if arViewModel.mode == .fetch {
                            SymbiotCard {
                                HStack(spacing: 12) {
                                    Image(systemName: "tennisball.fill")
                                        .foregroundColor(.white)
                                        .font(.system(size: 16, weight: .bold))

                                    Text("Fetch: \(fetchedBallsCount)")
                                        .font(.headline)
                                        .foregroundColor(Colors.Contrast.white)

                                    Spacer()

                                    // volitelné: reset počítadla
                                    Button("Reset") {
                                        fetchedBallsCount = 0
                                    }
                                    .font(.caption)
                                }
                                .padding(.vertical, 6)
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 100)
                        } else {
                            SymbiotCard {
                                HStack(spacing: 5) {
                                    ProgressBarVertical(
                                        value: symbiotViewModel.displayHunger / 100.0 + Double(addedFood)/100,
                                        color: Colors.Stats.hunger,
                                        icon: "fork.knife"
                                    )
                                    ProgressBarVertical(
                                        value: symbiotViewModel.displayEnergy / 100.0 + Double(addedEnergy) / 100,
                                        color: Colors.Stats.energy,
                                        icon: "bolt.fill"
                                    )
                                    ProgressBarVertical(
                                        value: symbiotViewModel.displayHappiness / 100.0,
                                        color: Colors.Stats.happiness,
                                        icon: "heart.fill"
                                    )
                                    ProgressBarVertical(
                                        value: symbiotViewModel.displayCleanliness / 100.0 + Double(addedClean) / 100,
                                        color: Colors.Stats.cleanliness,
                                        icon: "drop.fill"
                                    )
                                }
                            }
                            .id(symbiotViewModel.refreshToken)
                            .padding(.horizontal)
                            .padding(.bottom, 100)
                        }

                        
                        
                        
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
                                
                                Button("Sleep") {
                                    arViewModel.creature?.sleep()
                                }
                            
                                Button("Wake") {
                                    arViewModel.creature?.wakeUp()
                                    increaseStat(.energy, amount: 100)
                                    addedEnergy = 100
                                    
                                }
                                
                                Button("Sleepify") {
                                    arViewModel.creature?.wakeUp()
                                    increaseStat(.energy, amount: -10)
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
                                Button("Starve") {
                                    increaseStat(.hunger, amount: -50)
                                    
                                }
                                Button("Play") {
                                    arViewModel.creature?.playJumpAnimation()
                                    arViewModel.creature?.playJumpAnimation()
                                    arViewModel.creature?.playJumpAnimation()
                                    increaseStat(.happiness, amount: 50)
                                }
                                Button("-Clean") {
                                    increaseStat(.cleanliness, amount: -50)
                                }
                                Button("-Bore") {
                                    increaseStat(.happiness, amount: -50)
                                }
                                Button("Toggle fetch mode") {
                                    arViewModel.mode = (arViewModel.mode == .fetch) ? .walkToTap : .fetch
                                    refreshID = UUID()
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
                    addedFood += 15
                }
                
                arViewModel.onWashStroke = {
                        increaseStatNoRefresh(.cleanliness, amount: 1)
                    
                        addedClean += 1
                    
                    }
                arViewModel.onFetchCompleted = {
                    fetchedBallsCount += 1
                }
                
            }
            .onDisappear {
                symbiotViewModel.stopHeartbeat()
                symbiotViewModel.saveToDatabase()
                addedFood = 0
                addedClean = 0
                addedEnergy = 0
                addedMood = 0
                fetchedBallsCount = 0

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
