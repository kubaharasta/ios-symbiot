//
//  StressCalculator.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import Foundation

struct StressCalculator {
    // Returns 0-100, where low stats = high stress
    static func calculateStress(
        hunger: Double,
        energy: Double,
        happiness: Double,
        cleanliness: Double
    ) -> Double {
        let hungerStress = (100.0 - hunger) * 0.25
        let energyStress = (100.0 - energy) * 0.25
        let happinessStress = (100.0 - happiness) * 0.25
        let cleanlinessStress = (100.0 - cleanliness) * 0.25
        
        let totalStress = hungerStress + energyStress + happinessStress + cleanlinessStress
        
        return min(100.0, max(0.0, totalStress))
    }
    
    static func averageStress(from snapshots: [StatSnapshotEntity], days: Int) -> Double {
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        
        let recentSnapshots = snapshots.filter { snapshot in
            guard let timestamp = snapshot.timestamp else { return false }
            return timestamp >= cutoffDate
        }
        
        guard !recentSnapshots.isEmpty else { return 0.0 }
        
        let totalStress = recentSnapshots.reduce(0.0) { sum, snapshot in
            if snapshot.calculatedStress > 0 {
                return sum + snapshot.calculatedStress
            } else {
                return sum + calculateStress(
                    hunger: snapshot.hunger,
                    energy: snapshot.energy,
                    happiness: snapshot.happiness,
                    cleanliness: snapshot.cleanliness
                )
            }
        }
        
        return totalStress / Double(recentSnapshots.count)
    }
}
