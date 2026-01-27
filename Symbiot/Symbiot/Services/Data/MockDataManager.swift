//
//  MockDataManager.swift
//  Symbiot
//
//  Created by Jakub Harašta on 16.01.2026.
//

import CoreData

final class MockDataManager: DataManaging {
    private let container: NSPersistentContainer
    private var symbiot: SymbiotEntity?

    var context: NSManagedObjectContext {
        container.viewContext
    }

    init() {
        container = NSPersistentContainer(name: "Symbiot")
        let description = NSPersistentStoreDescription()
        description.url = URL(fileURLWithPath: "/dev/null")
        container.persistentStoreDescriptions = [description]
        container.loadPersistentStores { _, _ in }
    }
    
    // MARK: - Symbiot CRUD
    func fetchSymbiot() -> SymbiotEntity? {
        if let existing = symbiot { return existing }
        return createSymbiot(name: "Mocky")
    }

    func createSymbiot(name: String?) -> SymbiotEntity {
        let newSymbiot = SymbiotEntity(context: context)
        newSymbiot.id = UUID()
        newSymbiot.name = name ?? "Mock Symbiot"
        
        let state = SymbiotStateEntity(context: context)
        state.currentHunger = 80.0
        state.currentEnergy = 90.0
        state.currentHappiness = 70.0
        state.currentCleanliness = 100.0
        newSymbiot.state = state
        
        let appearance = SymbiotAppearanceEntity(context: context)
        appearance.currentEnvironmentType = EnvironmentType.nature.rawValue
        newSymbiot.appearance = appearance
        
        self.symbiot = newSymbiot
        return newSymbiot
    }

    func saveSymbiot(_ symbiot: SymbiotEntity) {
        print("Mock: Saving...")
    }

    func updateSymbiotStats(_ symbiot: SymbiotEntity, hunger: Double?, energy: Double?, happiness: Double?, cleanliness: Double?) {
        if let hun = hunger { symbiot.state?.currentHunger = hun }
        if let en = energy { symbiot.state?.currentEnergy = en }
        if let hap = happiness { symbiot.state?.currentHappiness = hap }
        if let cl = cleanliness { symbiot.state?.currentCleanliness = cl }
    }

    // MARK: - Appearance & Snapshots
    func updateSymbiotAppearance(_ symbiot: SymbiotEntity, colorRed: Double?, colorGreen: Double?, colorBlue: Double?, environmentType: EnvironmentType?) {
        if let env = environmentType { symbiot.appearance?.currentEnvironmentType = env.rawValue }
    }

    func getStressLevels(lastDays days: Int, for symbiot: SymbiotEntity) -> [Double] {
        return [15.0, 25.5, 10.0, 40.2, 30.0]
    }
    
    func saveStatSnapshot(for symbiot: SymbiotEntity) {}

    func saveStatSnapshotInBackground(
        for symbiotID: NSManagedObjectID,
        hunger: Double,
        energy: Double,
        happiness: Double,
        cleanliness: Double
    ) {
        // Intentionally left blank for mock – no background persistence needed.
        print("MockDataManager: saveStatSnapshotInBackground called (no-op)")
    }

    func getStatSnapshots(lastDays days: Int, for symbiot: SymbiotEntity) -> [StatSnapshotEntity] { return [] }

    func cleanupOldSnapshots(keepDays: Int) {}
    
    func deleteData() {
        // self.symbiot = nil
        
        let entityNames = ["StatSnapshotEntity"]
        
        for entityName in entityNames {
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
            
            do {
                try container.persistentStoreCoordinator.execute(deleteRequest, with: context)
            } catch {
                let fetch = NSFetchRequest<NSManagedObject>(entityName: entityName)
                if let objects = try? context.fetch(fetch) {
                    for object in objects {
                        context.delete(object)
                    }
                }
            }
        }
        
        try? context.save()
        context.reset()
    }
}
