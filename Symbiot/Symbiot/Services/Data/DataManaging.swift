//
//  DataManaging.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import CoreData

protocol DataManaging {
    var context: NSManagedObjectContext { get }
    
    // Symbiot CRUD
    func createSymbiot(name: String?) -> SymbiotEntity
    func fetchSymbiot() -> SymbiotEntity?
    func saveSymbiot(_ symbiot: SymbiotEntity)
    func updateSymbiotStats(
        _ symbiot: SymbiotEntity,
        hunger: Double?,
        energy: Double?,
        happiness: Double?,
        cleanliness: Double?
    )
    
    // Appearance & Environment
    func updateSymbiotAppearance(
        _ symbiot: SymbiotEntity,
        colorRed: Double?,
        colorGreen: Double?,
        colorBlue: Double?,
        environmentType: EnvironmentType?
    )
    
    // Stat Snapshots
    func saveStatSnapshot(for symbiot: SymbiotEntity)
    func getStatSnapshots(lastDays days: Int, for symbiot: SymbiotEntity) -> [StatSnapshotEntity]
    func getStressLevels(lastDays days: Int, for symbiot: SymbiotEntity) -> [Double]
    func cleanupOldSnapshots(keepDays: Int)
    
    func deleteData()
}
