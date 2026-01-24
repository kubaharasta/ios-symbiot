//
//  StatDecayCalculator.swift
//  Symbiot
//
//  Created by Auto on 23.01.2026.
//

import Foundation

struct StatDecayCalculator {
    // Decay per second
    static let hungerDecayPerSecond: Double = 0.05 / 3600.0  // 5% per hour
    static let hungerDecaySleepPerSecond: Double = 0.025 / 3600.0  // 2.5% per hour (slower when sleeping)
    static let hygieneDecayPerSecond: Double = 0.02 / 3600.0  // 2% per hour
    static let happinessDecaySlowPerSecond: Double = 0.01 / 3600.0  // 1% per hour (slow)
    static let happinessDecayFastPerSecond: Double = 0.10 / 3600.0  // 10% per hour (fast when hungry)
    
    static func calculateDecayedStats(
        lastUpdateDate: Date,
        currentHunger: Double,
        currentHygiene: Double,
        currentHappiness: Double,
        isSleeping: Bool = false
    ) -> (hunger: Double, hygiene: Double, happiness: Double) {
        let timePassed = Date().timeIntervalSince(lastUpdateDate)
        
        // Hunger decay: 5% per hour normally, 2.5% per hour when sleeping
        let hungerDecayRate = isSleeping ? hungerDecaySleepPerSecond : hungerDecayPerSecond
        let hungerLoss = timePassed * hungerDecayRate
        let newHunger = max(0.0, min(100.0, currentHunger - (hungerLoss * 100.0)))
        
        // Hygiene decay: 2% per hour
        let hygieneLoss = timePassed * hygieneDecayPerSecond
        let newHygiene = max(0.0, min(100.0, currentHygiene - (hygieneLoss * 100.0)))
        
        // Happiness decay: calculate in phases if hunger crosses 30% threshold
        let newHappiness: Double
        if currentHunger >= 30.0 && newHunger < 30.0 {
            // Hunger crosses threshold during this period
            // Calculate time until hunger hits 30%
            let hungerDropToThreshold = currentHunger - 30.0
            let timeToThreshold = hungerDropToThreshold / (hungerDecayRate * 100.0)
            
            // Apply slow decay until threshold
            let slowDecayTime = min(timeToThreshold, timePassed)
            let slowHappinessLoss = slowDecayTime * happinessDecaySlowPerSecond
            let happinessAfterSlow = max(0.0, min(100.0, currentHappiness - (slowHappinessLoss * 100.0)))
            
            // Apply fast decay after threshold
            let fastDecayTime = max(0.0, timePassed - timeToThreshold)
            let fastHappinessLoss = fastDecayTime * happinessDecayFastPerSecond
            newHappiness = max(0.0, min(100.0, happinessAfterSlow - (fastHappinessLoss * 100.0)))
        } else {
            // Hunger stays on one side of threshold
            let happinessDecayRate = newHunger < 30.0 ? happinessDecayFastPerSecond : happinessDecaySlowPerSecond
            let happinessLoss = timePassed * happinessDecayRate
            newHappiness = max(0.0, min(100.0, currentHappiness - (happinessLoss * 100.0)))
        }
        
        return (newHunger, newHygiene, newHappiness)
    }
    
    // Energy based on time of day (circadian rhythm)
    static func calculateEnergyFromTime() -> Double {
        let calendar = Calendar.current
        let now = Date()
        let hour = calendar.component(.hour, from: now)
        let minute = calendar.component(.minute, from: now)
        
        switch hour {
        case 7..<21:  // Day: 07:00 - 21:00
            return 90.0
            
        case 21..<23:  // Wind down: 21:00 - 23:00
            // Linear drop from 90% to 20% over 2 hours
            let minutesSince21 = Double((hour - 21) * 60 + minute)
            let progress = min(1.0, minutesSince21 / 120.0)
            return 90.0 - (70.0 * progress)
            
        default:  // Sleep: 23:00 - 07:00
            return 0.0
        }
    }
    
    static func isSleeping() -> Bool {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: Date())
        return hour >= 23 || hour < 7
    }
}
