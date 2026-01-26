//
//  Colors.swift
//  Symbiot
//
//  Created by Jakub Harašta on 20.01.2026.
//

import SwiftUI
import Combine

// Observable object for reactive primary color
#if os(iOS)
@MainActor
final class ObservableColors: ObservableObject {
    static let shared = ObservableColors()
    
    @Published var primary: Color = Color("Primary")
    
    private var cancellables = Set<AnyCancellable>()
    private var updateTimer: Timer?
    
    private init() {
        updatePrimaryColor()
        startUpdateTimer()
        
        // Observe color scheme changes
        NotificationCenter.default.publisher(for: NSNotification.Name("ColorSchemeChanged"))
            .sink { [weak self] _ in
                self?.updatePrimaryColor()
            }
            .store(in: &cancellables)
    }
    
    private func startUpdateTimer() {
        updateTimer = Timer.scheduledTimer(withTimeInterval: 0.3, repeats: true) { [weak self] _ in
            self?.updatePrimaryColor()
        }
    }
    
    private func updatePrimaryColor() {
        let dataManager: DataManaging = DIContainer.shared.resolve()
        if let symbiot = dataManager.fetchSymbiot() {
            // getCurrentColor() uses:
            // - For mood: current happiness (updates everywhere)
            // - For location: stored appearance color (only updates when saved from AR)
            let newColor = ColorSchemeManager.shared.getCurrentColor(for: symbiot)
            if newColor != primary {
                primary = newColor
            }
        } else {
            if primary != Color("Primary") {
                primary = Color("Primary")
            }
        }
    }
    
    deinit {
        updateTimer?.invalidate()
    }
}
#endif

#if os(watchOS)
/// Simple observable holder for the primary accent color on watchOS.
/// Updated via WatchConnectivity messages from the iPhone.
@MainActor
final class WatchObservableColors: ObservableObject {
    static let shared = WatchObservableColors()
    
    @Published var primary: Color = Color("Primary")
    
    private init() {}
}
#endif

enum Colors {
    static let background = Color("Background")
    
    // Dynamic color from symbiot, falls back to asset color
    // On iOS/watchOS, use observable singletons for reactive updates
    static var primary: Color {
        #if os(iOS)
        return ObservableColors.shared.primary
        #elseif os(watchOS)
        return WatchObservableColors.shared.primary
        #else
        return Color("Primary")
        #endif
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
