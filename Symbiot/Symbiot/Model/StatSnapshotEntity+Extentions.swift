//
//  StatSnapshotEntity+Extentions.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import CoreData
import Foundation

extension StatSnapshotEntity {
    /// Convenience initializer
    convenience init(
        context: NSManagedObjectContext,
        symbiot: SymbiotEntity,
        hunger: Double,
        energy: Double,
        happiness: Double,
        cleanliness: Double
    ) {
        self.init(context: context)
        self.id = UUID()
        self.timestamp = Date()
        self.symbiot = symbiot
        self.hunger = hunger
        self.energy = energy
        self.happiness = happiness
        self.cleanliness = cleanliness
        self.calculatedStress = StressCalculator.calculateStress(
            hunger: hunger,
            energy: energy,
            happiness: happiness,
            cleanliness: cleanliness
        )
    }
    
    /// Fetch snapshots for last N days
    static func fetchLastDays(
        _ days: Int,
        for symbiot: SymbiotEntity,
        context: NSManagedObjectContext
    ) -> [StatSnapshotEntity] {
        let request = NSFetchRequest<StatSnapshotEntity>(entityName: "StatSnapshotEntity")
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        
        request.predicate = NSPredicate(
            format: "symbiot == %@ AND timestamp >= %@",
            symbiot,
            cutoffDate as NSDate
        )
        request.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: true)]
        
        do {
            return try context.fetch(request)
        } catch {
            print("Error fetching stat snapshots: \(error.localizedDescription)")
            return []
        }
    }
}
