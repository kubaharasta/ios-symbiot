//
//  SymbiotViewModel.swift
//  Symbiot
//
//  Created by Auto on 23.01.2026.
//

import Foundation
import SwiftUI
import Combine
import CoreHaptics
import CoreData

@MainActor
@Observable
class SymbiotViewModel {
    
    private let hapticManager: HapticManaging
    // Transient display values (updated in real-time)
    var displayHunger: Double = 50.0
    var displayEnergy: Double = 50.0
    var displayHappiness: Double = 50.0
    var displayCleanliness: Double = 50.0
    
    // Reference to CoreData entity
    private var symbiotEntity: SymbiotEntity?
    
    // Data manager
    private let dataManager: DataManaging
    
    #if os(iOS)
    // Notification manager
    private var notificationManager: NotificationManaging {
        DIContainer.shared.resolve()
    }
    #endif
    
    // Timer for heartbeat
    private var timer: Timer?
    private let heartbeatInterval: TimeInterval = 5.0 // Update every 5 seconds
    
    // Track previous hunger for notification threshold detection
    private var previousHunger: Double?
    
    // Decay rates per tick (5 seconds)
    // Hunger: 5% per hour = 0.05 / 720 ticks per hour = 0.000069 per tick
    private let hungerDropPerTick: Double = 0.05 / 720.0
    private let hungerDropPerTickSleep: Double = 0.025 / 720.0 // Slower when sleeping
    // Hygiene: 2% per hour = 0.02 / 720 = 0.000028 per tick
    private let hygieneDropPerTick: Double = 0.02 / 720.0
    // Happiness: 1% per hour (slow) or 10% per hour (fast when hungry)
    private let happinessDropSlowPerTick: Double = 0.01 / 720.0
    private let happinessDropFastPerTick: Double = 0.10 / 720.0
    
    // Last update timestamp for catch-up
    private var lastTickDate: Date?
    
    //zzzzzzzz
    var isSleeping: Bool = false

    private let sleepHour = 23
    private let wakeHour = 6
    
    // Saving snapshots ~ every minute
    private var ticksSinceLastSave: Int = 0
    private let saveIntervalTicks: Int = 12
    
    init(dataManager: DataManaging) {
        self.hapticManager = DIContainer.shared.resolve()
        self.dataManager = dataManager
        loadFromDatabase()
        print("SymbiotViewModel init:", ObjectIdentifier(self))
        
        // Listen for stats updates from watch
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("SymbiotStatsUpdatedFromWatch"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.loadFromDatabase()
            self?.forceRefresh()
            print("SymbiotViewModel: Reloaded stats from CoreData after watch action")
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    func startHeartbeat() {
        updateSleepStateIfNeeded()
        stopHeartbeat()
        
        timer = Timer.scheduledTimer(withTimeInterval: heartbeatInterval, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.tick()
            }
        }
        
        // Ensure timer runs in common mode (works during scrolling/interaction)
        if let timer = timer {
            RunLoop.current.add(timer, forMode: .common)
        }
    }
    
    func stopHeartbeat() {
        timer?.invalidate()
        timer = nil
    }
    
    func loadFromDatabase() {
        guard let symbiot = dataManager.fetchSymbiot(),
              let state = symbiot.state else {
            return
        }
        
        symbiotEntity = symbiot
        
        // Load values with catch-up decay already applied by fetchSymbiot
        displayHunger = state.currentHunger
        displayEnergy = state.currentEnergy
        displayHappiness = state.currentHappiness
        displayCleanliness = state.currentCleanliness
        
        previousHunger = displayHunger
        lastTickDate = state.lastStatsUpdateAt ?? Date()
    }
    
    func tick() {
        guard let lastUpdate = lastTickDate else {
            lastTickDate = Date()
            return
        }
        
        let isSleeping = StatDecayCalculator.isSleeping()
        
        // Calculate time since last tick (should be ~5 seconds, but handle edge cases)
        let timeSinceLastTick = Date().timeIntervalSince(lastUpdate)
        let ticksPassed = max(1.0, timeSinceLastTick / heartbeatInterval)
        
        // Update hunger (slower when sleeping)
        let oldHunger = displayHunger
        let hungerRate = isSleeping ? hungerDropPerTickSleep : hungerDropPerTick
        displayHunger = max(0.0, min(100.0, displayHunger - (hungerRate * 100.0 * ticksPassed)))
        
        // Check hunger thresholds for notifications
        #if os(iOS)
        notificationManager.scheduleHungerNotification(
            for: displayHunger,
            previousHunger: previousHunger
        )
        #endif
        previousHunger = oldHunger
        
        // Update hygiene
        displayCleanliness = max(0.0, min(100.0, displayCleanliness - (hygieneDropPerTick * 100.0 * ticksPassed)))
        
        // Update happiness (fast if hungry, slow otherwise)
        let happinessRate = displayHunger < 30.0 ? happinessDropFastPerTick : happinessDropSlowPerTick
        displayHappiness = max(0.0, min(100.0, displayHappiness - (happinessRate * 100.0 * ticksPassed)))
        
        // Update energy based on circadian rhythm
        displayEnergy = StatDecayCalculator.calculateEnergyFromTime()
        
        // Update last tick date
        lastTickDate = Date()
        forceRefresh()
        
        // ✅ Pokud je symbiot ve stresu, občas "cukne" haptikou (vibrace jednou za minutu/save)
        if ticksSinceLastSave == 0 && (displayHunger < 10 || displayEnergy < 10) {
            hapticsWarning()
        }
        
        // Update color if mood-based scheme is active
        // Mood colors should update everywhere when happiness changes
        #if os(iOS)
        if ColorSchemeManager.shared.currentScheme == .mood {
            updateColorFromHappiness()
        }
        
        #endif
        
        ticksSinceLastSave += 1
        if ticksSinceLastSave >= saveIntervalTicks {
            saveToDatabase()
            ticksSinceLastSave = 0
            print("Automatický snapshot uložen během heartbeat")
        }
        
        updateSleepStateIfNeeded()


    }
    
    func saveToDatabase() {
        guard let symbiot = symbiotEntity,
              let state = symbiot.state else {
            return
        }

        // 1) Update current state on main context
        state.currentHunger = displayHunger
        state.currentEnergy = displayEnergy
        state.currentHappiness = displayHappiness
        state.currentCleanliness = displayCleanliness
        state.lastStatsUpdateAt = lastTickDate ?? Date()

        // 2) Persist the current state on main context
        dataManager.saveSymbiot(symbiot)

        // 3) Offload historical snapshot creation to a background context
        dataManager.saveStatSnapshotInBackground(
            for: symbiot.objectID,
            hunger: displayHunger,
            energy: displayEnergy,
            happiness: displayHappiness,
            cleanliness: displayCleanliness
        )

        // 4) Keep color and watch updates on main thread
        #if os(iOS)
        ColorSchemeManager.shared.updateSymbiotColor(
            symbiot: symbiot,
            dataManager: dataManager,
            animated: false
        )

        let watchConnector: WatchConnecting = DIContainer.shared.resolve()
        watchConnector.sendCurrentStatsToWatch()
        #endif
    }
    
    func updateStat(_ stat: StatType, amount: Double) {
        switch stat {
        case .hunger:
            displayHunger = max(0.0, min(100.0, displayHunger + amount))
        case .energy:
            displayEnergy = max(0.0, min(100.0, displayEnergy + amount))
        case .happiness:
            displayHappiness = max(0.0, min(100.0, displayHappiness + amount))
        case .cleanliness:
            displayCleanliness = max(0.0, min(100.0, displayCleanliness + amount))
        }
        
        let newValue: Double
        switch stat {
            case .hunger: newValue = displayHunger
            case .energy: newValue = displayEnergy
            case .happiness: newValue = displayHappiness
            case .cleanliness: newValue = displayCleanliness
        }
                
        if newValue == 100.0 {
            print("🎉 SUCCESS HAPTIKA!")
            hapticsSuccess()
        } else if amount > 0 {
            hapticsSelection()
        }
        
        // Immediately save stat changes
        saveToDatabase()
        loadFromDatabase() // Reload to sync with CoreData
        forceRefresh()
    }
    
    var refreshToken = UUID()

    func forceRefresh() {
        refreshToken = UUID()
    }
    
    //ZZZ funkce
    func updateSleepStateIfNeeded(date: Date = Date()) {
        let hour = Calendar.current.component(.hour, from: date)

        let shouldSleep: Bool
        if sleepHour > wakeHour {
            // interval přes půlnoc (23 → 6)
            shouldSleep = hour >= sleepHour || hour < wakeHour
        } else {
            shouldSleep = hour >= sleepHour && hour < wakeHour
        }

        print("sleep check | hour=\(hour) sleepHour=\(sleepHour) wakeHour=\(wakeHour) shouldSleep=\(shouldSleep) was=\(isSleeping)")

        if shouldSleep != isSleeping {
            isSleeping = shouldSleep
            print("isSleeping changed -> \(isSleeping)")
        }
    }

    
    #if os(iOS)
    private func updateColorFromHappiness() {
        guard let symbiot = symbiotEntity else { return }
        
        ColorSchemeManager.shared.updateSymbiotColor(
            symbiot: symbiot,
            dataManager: dataManager,
            animated: true
        )
    }
    #endif
    
    // DEBUG func to force high stress
    func debug_forceHighStress() {
        displayHunger = 0.0
        displayEnergy = 0.0
        displayHappiness = 10.0
        displayCleanliness = 10.0
        
        saveToDatabase()
        forceRefresh()
        print("DEBUG: Stres nastaven na vysokou hodnotu přes statistiky")
    }
    
    
    enum StatType {
        case hunger, energy, happiness, cleanliness
    }
}

extension SymbiotViewModel {
    // haptics feedback
    @MainActor
    func hapticsWarning() {
        hapticManager.playWarning()
    }
    
    @MainActor
    func hapticsSelection() {
        hapticManager.playSelection()
    }
    
    @MainActor
    func hapticsSuccess() {
        hapticManager.playSuccess()
    }
}
