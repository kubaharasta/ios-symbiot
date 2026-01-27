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

    /// Saves a stat snapshot for the given symbiot on a background context.
    /// - Parameters:
    ///   - symbiotID: The objectID of the `SymbiotEntity` to create a snapshot for.
    ///   - hunger: Current hunger value.
    ///   - energy: Current energy value.
    ///   - happiness: Current happiness value.
    ///   - cleanliness: Current cleanliness value.
    func saveStatSnapshotInBackground(
        for symbiotID: NSManagedObjectID,
        hunger: Double,
        energy: Double,
        happiness: Double,
        cleanliness: Double
    )
    
    func deleteData()
}
