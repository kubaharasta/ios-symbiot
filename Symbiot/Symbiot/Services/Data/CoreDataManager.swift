//
//  CoreDataManager.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import CoreData

final class CoreDataManager: DataManaging {
    private let container: NSPersistentContainer
    
    var context: NSManagedObjectContext {
        container.viewContext
    }
    
    #if os(iOS)
    private var notificationManager: NotificationManaging {
        DIContainer.shared.resolve()
    }
    #endif
    
    init(container: NSPersistentContainer = NSPersistentContainer(name: "Symbiot")) {
        self.container = container
        container.loadPersistentStores { _, error in
            if let error = error {
                print("Cannot create persistent store: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Symbiot CRUD
    
    func createSymbiot(name: String?) -> SymbiotEntity {
        let symbiot = SymbiotEntity(context: context)
        symbiot.id = UUID()
        symbiot.name = name
        symbiot.createdAt = Date()
        symbiot.lastInteractionAt = Date()
        
        let state = SymbiotStateEntity(context: context)
        state.currentHunger = 50.0
        state.currentEnergy = 50.0
        state.currentHappiness = 50.0
        state.currentCleanliness = 50.0
        state.lastStatsUpdateAt = Date()
        symbiot.state = state
        
        let appearance = SymbiotAppearanceEntity(context: context)
        #if os(iOS)
        let initialColor = MoodColorCalculator.calculateColor(from: state.currentHappiness)
        appearance.primaryColorRed = initialColor.red
        appearance.primaryColorGreen = initialColor.green
        appearance.primaryColorBlue = initialColor.blue
        #else
        appearance.primaryColorRed = 0.5
        appearance.primaryColorGreen = 0.5
        appearance.primaryColorBlue = 0.5
        #endif
        appearance.currentEnvironmentType = EnvironmentType.unknown.rawValue
        appearance.lastEnvironmentCheckAt = Date()
        symbiot.appearance = appearance
        
        save()
        return symbiot
    }
    
    func fetchSymbiot() -> SymbiotEntity? {
        let request = NSFetchRequest<SymbiotEntity>(entityName: "SymbiotEntity")
        request.fetchLimit = 1
        
        do {
            guard let symbiot = try context.fetch(request).first else { return nil }
            applyStatDecay(to: symbiot)
            return symbiot
        } catch {
            print("Error fetching symbiot: \(error.localizedDescription)")
            return nil
        }
    }
    
    private func applyStatDecay(to symbiot: SymbiotEntity) {
        guard let state = symbiot.state,
              let lastUpdate = state.lastStatsUpdateAt else { return }
        
        #if os(iOS)
        let isSleeping = StatDecayCalculator.isSleeping()
        let previousEnergy = state.currentEnergy
        let previousHunger = state.currentHunger
        
        // Apply decay to hunger, hygiene, and happiness
        let decayed = StatDecayCalculator.calculateDecayedStats(
            lastUpdateDate: lastUpdate,
            currentHunger: state.currentHunger,
            currentHygiene: state.currentCleanliness,
            currentHappiness: state.currentHappiness,
            isSleeping: isSleeping
        )
        
        state.currentHunger = decayed.hunger
        state.currentCleanliness = decayed.hygiene
        state.currentHappiness = decayed.happiness
        
        // Check hunger thresholds for notifications
        checkHungerNotifications(currentHunger: decayed.hunger, previousHunger: previousHunger)
        
        // Energy based on circadian rhythm
        let newEnergy = StatDecayCalculator.calculateEnergyFromTime()
        
        // If waking up from sleep, recover to 100%
        if previousEnergy == 0.0 && newEnergy > 0.0 {
            state.currentEnergy = 100.0
        } else {
            state.currentEnergy = newEnergy
        }
        #endif
        
        state.lastStatsUpdateAt = Date()
        save()
    }
    
    func saveSymbiot(_ symbiot: SymbiotEntity) {
        symbiot.state?.lastStatsUpdateAt = Date()
        save()
    }
    
    func updateSymbiotStats(
        _ symbiot: SymbiotEntity,
        hunger: Double?,
        energy: Double?,
        happiness: Double?,
        cleanliness: Double?
    ) {
        guard let state = symbiot.state else { return }
        
        let happinessChanged = happiness != nil && state.currentHappiness != happiness
        let previousHunger = hunger != nil ? state.currentHunger : nil
        
        if let hunger = hunger {
            state.currentHunger = min(100.0, max(0.0, hunger))
        }
        if let energy = energy {
            state.currentEnergy = min(100.0, max(0.0, energy))
        }
        if let happiness = happiness {
            state.currentHappiness = min(100.0, max(0.0, happiness))
        }
        if let cleanliness = cleanliness {
            state.currentCleanliness = min(100.0, max(0.0, cleanliness))
        }
        
        #if os(iOS)
        // Check hunger thresholds for notifications
        if let newHunger = hunger {
            checkHungerNotifications(currentHunger: newHunger, previousHunger: previousHunger)
        }
        
        if happinessChanged || ColorSchemeManager.shared.currentScheme == .mood {
            ColorSchemeManager.shared.updateSymbiotColor(
                symbiot: symbiot,
                dataManager: self,
                animated: true
            )
        }
        #endif
        
        state.lastStatsUpdateAt = Date()
        save()
    }
    
    // MARK: - Appearance & Environment
    
    func updateSymbiotAppearance(
        _ symbiot: SymbiotEntity,
        colorRed: Double?,
        colorGreen: Double?,
        colorBlue: Double?,
        environmentType: EnvironmentType?
    ) {
        guard let appearance = symbiot.appearance else { return }
        
        if let colorRed = colorRed {
            appearance.primaryColorRed = min(1.0, max(0.0, colorRed))
        }
        if let colorGreen = colorGreen {
            appearance.primaryColorGreen = min(1.0, max(0.0, colorGreen))
        }
        if let colorBlue = colorBlue {
            appearance.primaryColorBlue = min(1.0, max(0.0, colorBlue))
        }
        if let environmentType = environmentType {
            appearance.currentEnvironmentType = environmentType.rawValue
            appearance.lastEnvironmentCheckAt = Date()
        }
        
        save()
    }
    
    // MARK: - Stat Snapshots
    
    func saveStatSnapshot(for symbiot: SymbiotEntity) {
        guard let state = symbiot.state else { return }
        
        let snapshot = StatSnapshotEntity(
            context: context,
            symbiot: symbiot,
            hunger: state.currentHunger,
            energy: state.currentEnergy,
            happiness: state.currentHappiness,
            cleanliness: state.currentCleanliness
        )
        
        print("Snapshot vytvořen v čase: \(snapshot.timestamp ?? Date())")
        
        save()
    }

    func saveStatSnapshotInBackground(
        for symbiotID: NSManagedObjectID,
        hunger: Double,
        energy: Double,
        happiness: Double,
        cleanliness: Double
    ) {
        container.performBackgroundTask { context in
            do {
                guard let symbiot = try? context.existingObject(with: symbiotID) as? SymbiotEntity else {
                    return
                }

                let snapshot = StatSnapshotEntity(
                    context: context,
                    symbiot: symbiot,
                    hunger: hunger,
                    energy: energy,
                    happiness: happiness,
                    cleanliness: cleanliness
                )

                print("Background snapshot vytvořen v čase: \(snapshot.timestamp ?? Date())")

                if context.hasChanges {
                    try context.save()
                }
            } catch {
                print("Background saveStatSnapshot error: \(error.localizedDescription)")
            }
        }
    }
    
    func getStatSnapshots(lastDays days: Int, for symbiot: SymbiotEntity) -> [StatSnapshotEntity] {
        return StatSnapshotEntity.fetchLastDays(days, for: symbiot, context: context)
    }
    
    func getStressLevels(lastDays days: Int, for symbiot: SymbiotEntity) -> [Double] {
        let snapshots = getStatSnapshots(lastDays: days, for: symbiot)
        return snapshots.map { snapshot in
            if snapshot.calculatedStress > 0 {
                return snapshot.calculatedStress
            } else {
                return StressCalculator.calculateStress(
                    hunger: snapshot.hunger,
                    energy: snapshot.energy,
                    happiness: snapshot.happiness,
                    cleanliness: snapshot.cleanliness
                )
            }
        }
    }
    
    func cleanupOldSnapshots(keepDays: Int = 30) {
        let request = NSFetchRequest<StatSnapshotEntity>(entityName: "StatSnapshotEntity")
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -keepDays, to: Date()) ?? Date()
        request.predicate = NSPredicate(format: "timestamp < %@", cutoffDate as NSDate)
        
        do {
            let oldSnapshots = try context.fetch(request)
            oldSnapshots.forEach { context.delete($0) }
            save()
        } catch {
            print("Error cleaning up snapshots: \(error.localizedDescription)")
        }
    }
    
    func deleteData() {
        let entities = ["StatSnapshotEntity"] // teď jen historie
        
        entities.forEach { entityName in
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
            let batchDeleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
            
            do {
                try context.execute(batchDeleteRequest)
                try context.save()
                print("Deleted all instances of \(entityName)")
            } catch {
                print("Error deleting \(entityName): \(error.localizedDescription)")
            }
        }
        
        context.reset()
    }
    
    // MARK: - Private Helpers
    
    #if os(iOS)
    private func checkHungerNotifications(currentHunger: Double, previousHunger: Double?) {
        notificationManager.scheduleHungerNotification(
            for: currentHunger,
            previousHunger: previousHunger
        )
    }
    #endif
    
    private func save() {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Cannot save context: \(error.localizedDescription)")
            }
        }
    }
}
