//
//  Colors.swift
//  Symbiot
//
//  Created by Jakub Harašta on 20.01.2026.
//

import SwiftUI

enum Colors {
    static let background = Color("Background")
    
    // Dynamic color from symbiot, falls back to asset color
    static var primary: Color {
        #if os(iOS)
        let dataManager: DataManaging = DIContainer.shared.resolve()
        if let symbiot = dataManager.fetchSymbiot() {
            return ColorSchemeManager.shared.getCurrentColor(for: symbiot)
        }
        #endif
        return Color("Primary")
    }
    
    static let secondary = Color("Secondary")

    enum Stats {
        static let hunger = Color("Hunger")
        static let energy = Color("Energy")
        static let happiness = Color("Happiness")
        static let cleanliness = Color("Cleanliness")
    }

    enum Mood {
        static let happy = Color("Happy")
        static let stressed = Color("Stressed")
        static let neutral = Color("Neutral")
        static let tired = Color("Tired")
    }

    enum Environment {
        static let city = Color("City")
        static let nature = Color("Nature")
        static let unknown = Color("Unknown")
    }

    enum Contrast {
        static let white = Color.white
        static let gray200 = Color("Contrast200")
        static let gray500 = Color("Contrast500")
        static let gray800 = Color("Contrast800")
    }
    
    enum Functional {
        static let delete = Color("Red")
        static let pink = Color("PinkExperiment")
    }
}
