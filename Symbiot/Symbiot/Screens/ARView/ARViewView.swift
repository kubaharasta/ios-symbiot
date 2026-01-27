//
//  ARView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI
import CoreData
import Combine

struct ARViewView: View {
    @State private var showActions = false
    
    @State private var lastAppliedExpression: CreatureEntity.Expression? = nil
    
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
    
    #if os(iOS)
    @EnvironmentObject private var colors: ObservableColors
    @State private var colorUpdateTrigger: Int = 0
    @State private var cancellables = Set<AnyCancellable>()
    @State private var lastKnownColor: (red: Double, green: Double, blue: Double)?
    #endif

    
    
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
                            if arViewModel.mode == .fetch {
                                Button("End fetch") {
                                    symbiotViewModel.hapticsSelection()
                                    increaseStat(.happiness, amount: Double((fetchedBallsCount * 1000) / 100) )
                                    increaseStat(.energy, amount: Double(-25) )
                                    arViewModel.mode = (arViewModel.mode == .fetch) ? .walkToTap : .fetch
                                    
                                }
                                .padding(.horizontal)
                                #if os(iOS)
                                .buttonStyle(.primary(color: colors.primary))
                                .id("endFetch-\(colorUpdateTrigger)")
                                #else
                                .buttonStyle(.primary)
                                #endif
                            }
                            else {
                                Button(symbiotViewModel.isSleeping ? " Sleeping" : "Interactions") {
                                    symbiotViewModel.hapticsSelection()
                                    showActions.toggle()
                                }
                                .padding(.horizontal)
                                #if os(iOS)
                                .buttonStyle(.primary(color: colors.primary))
                                .id("interactions-\(colorUpdateTrigger)")
                                #else
                                .buttonStyle(.primary)
                                #endif
                                .confirmationDialog(
                                    "Choose interaction",
                                    isPresented: $showActions,
                                    titleVisibility: .visible
                                ) {
                                    Button("Drop food") {
                                        symbiotViewModel.hapticsSelection()
                                        arViewModel.clearApples()
                                        arViewModel.spawnApples()
                                        
                                    }
                                    Button("Play fetch") {
                                        symbiotViewModel.hapticsSelection()
                                        arViewModel.mode = (arViewModel.mode == .fetch) ? .walkToTap : .fetch
                                        refreshID = UUID()
                                    }
                                    /*
                                     // asi nebude potřeba
                                    Button("Choose cosmetic") {
                                        
                                    }
                                     */
                                    /*Button("Fetch (přines)") { arViewModel.mode = .fetch }
                                    Button("Walk") { arViewModel.mode = .walkToTap }
                                    Button("Wash") { /* až bude wash mode, přepni sem */ }*/
                                    Button("Cancel", role: .cancel) { }
                                }
                                .disabled(symbiotViewModel.isSleeping)

                            }
                            
                           VStack(spacing: 2) {
                            //Text("Debug")
                            
                            // Animation buttons
                            //HStack(spacing: 12) {
                                
                                /*Button("Jump") {
                                    arViewModel.creature?.playJumpAnimation()
                                }*/
                               /*
                                Button(":)") {
                                    arViewModel.creature?.setExpression(.happy)
                                }
                               Button(":l") {
                                   arViewModel.creature?.setExpression(.neutral)
                               }
                               Button(":(") {
                                   arViewModel.creature?.setExpression(.sad)
                               }*/
                            /*
                                Button("Wake") {
                                    arViewModel.creature?.wakeUp()
                                    increaseStat(.energy, amount: 1000)
                                    addedEnergy = 100
                                    
                                }
                                
                                Button("Sleepify") {
                                    //arViewModel.creature?.wakeUp()
                                    increaseStat(.energy, amount: -50)
                                }
                                Button("Starve") {
                                    increaseStat(.hunger, amount: -50)
                                    
                                }
                                Button("Dirt") {
                                    increaseStat(.cleanliness, amount: -50)
                                }
                                Button("Bore") {
                                    increaseStat(.happiness, amount: -50)
                                }

                            }
                            
                             */
                        }
                        //.padding()
                        //.background(.ultraThinMaterial)
                        //.cornerRadius(14)
                        .padding()
                             
                    }
                }
            }
            //.navigationTitle("Symbiot AR")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Settings") {
                        onSettingsTap()
                        symbiotViewModel.hapticsSelection()
                    }
                }
            }
            .onAppear {
                loadSymbiot()
                // symbiotViewModel.startHeartbeat() // to už je řešeno v SymbiotApp
                
                //  Allow environment DNA to change only while AR screen is visible
                #if os(iOS)
                if ColorSchemeManager.shared.currentScheme == .location {
                    EnvironmentScanner.shared.startScanning()
                }
                #endif
                #if os(iOS)
                setupColorObserver()
                #endif

                //  propojení AR → staty
                arViewModel.onApplePicked = {
                    increaseStatNoRefresh(.hunger, amount: 15)
                    //addedFood += 15
                }
                
                arViewModel.onWashStroke = {
                        increaseStatNoRefresh(.cleanliness, amount: 1)
                    
                        //addedClean += 1
                    
                    }
                arViewModel.onFetchCompleted = {
                    fetchedBallsCount += 1
                }
                
                DispatchQueue.main.async {
                    applyCreatureState()
                }

                print("env SymbiotViewModel:", ObjectIdentifier(symbiotViewModel))

                
            }
            .onDisappear {
                // symbiotViewModel.stopHeartbeat() // to už je řešeno v SymbiotApp
                // symbiotViewModel.saveToDatabase() // tohle taky
                #if os(iOS)
                // Stop ML-based DNA updates as soon as user leaves AR
                EnvironmentScanner.shared.stopScanning()
                #endif
                addedFood = 0
                addedClean = 0
                addedEnergy = 0
                addedMood = 0
                fetchedBallsCount = 0
                #if os(iOS)
                cancellables.removeAll()
                #endif
            }
            .onChange(of: symbiotViewModel.isSleeping) { _, _ in
                applyCreatureState()
            }
            .onChange(of: arViewModel.creature != nil) { _, _ in
                applyCreatureState()
            }
            .onChange(of: symbiotViewModel.displayHappiness) { _, _ in
                applyCreatureState()
            }
            .onChange(of: symbiotViewModel.displayHunger) { _, _ in
                applyCreatureState()
            }



            
            
        }
    }
    private func applyCreatureState() {
        guard let creature = arViewModel.creature else { return }

        // 1) spánek
        if symbiotViewModel.isSleeping {
            creature.sleep()
            creature.stopCrying() // během spánku neplakat (volitelné, ale doporučené)
            return
        } else {
            creature.wakeUp()
        }

        // 2) pláč (priorita nad výrazem)
        let shouldCry = symbiotViewModel.displayHunger <= 25.0
        if shouldCry {
            creature.startCrying()
            creature.setExpression(.sad) // ✅ vynutit
            return
        } else {
            creature.stopCrying()
        }

        // 3) výraz z nálady
        applyExpressionFromMood()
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
    
    private func applyExpressionFromMood() {
        guard let creature = arViewModel.creature else { return }

        // pokud spí, výraz neřeš (nebo ho můžeš nastavit na neutral)
        if symbiotViewModel.isSleeping { return }

        let happiness = symbiotViewModel.displayHappiness

        let expression: CreatureEntity.Expression
        switch happiness {
        case 70...100:
            expression = .happy
        case 0..<35:
            expression = .sad
        default:
            expression = .neutral
        }

        // nevolat pořád dokola stejný výraz
        if lastAppliedExpression != expression {
            creature.setExpression(expression)
            lastAppliedExpression = expression
        }
    }

    #if os(iOS)
    private func setupColorObserver() {
        // Observe when symbiot appearance changes in CoreData
        // This ensures creature color and UI updates when color scheme changes
        Timer.publish(every: 0.5, on: .main, in: .common)
            .autoconnect()
            .sink { [self] _ in
                // Pause color / UI updates while the interactions menu is open
                if showActions {
                    return
                }

                // Reload symbiot to get latest appearance
                loadSymbiot()
                
                // Check if symbiot appearance changed
                guard let symbiot = dataManager.fetchSymbiot(),
                      let appearance = symbiot.appearance,
                      let creature = arViewModel.creature else { return }
                
                let currentColor = (
                    red: appearance.primaryColorRed,
                    green: appearance.primaryColorGreen,
                    blue: appearance.primaryColorBlue
                )
                
                // Only update if color actually changed
                if let lastColor = lastKnownColor {
                    let threshold: Double = 0.01
                    if abs(lastColor.red - currentColor.red) < threshold &&
                       abs(lastColor.green - currentColor.green) < threshold &&
                       abs(lastColor.blue - currentColor.blue) < threshold {
                        return // Color hasn't changed significantly
                    }
                }
                
                // Update creature color
                let color = UIColor(
                    red: CGFloat(currentColor.red),
                    green: CGFloat(currentColor.green),
                    blue: CGFloat(currentColor.blue),
                    alpha: 1.0
                )
                creature.setColor(color)
                lastKnownColor = currentColor
                
                // Trigger UI update for buttons
                colorUpdateTrigger += 1
            }
            .store(in: &cancellables)
    }
    #endif
}


#Preview {
    ARViewView(onSettingsTap: { })
}
