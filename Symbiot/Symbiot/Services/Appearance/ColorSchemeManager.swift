//
//  ColorSchemeManager.swift
//  Symbiot
//
//  Created by Auto on 20.01.2026.
//

import Foundation
import SwiftUI
import CoreData

enum ColorSchemeType: String, Codable {
    case mood = "Symbiot mood"
    case location = "Symbiot location"
}

@Observable
class ColorSchemeManager {
    static let shared = ColorSchemeManager()
    
    private let userDefaults = UserDefaults.standard
    private let colorSchemeKey = "symbiot_color_scheme"
    
    var currentScheme: ColorSchemeType {
        get {
            if let data = userDefaults.data(forKey: colorSchemeKey),
               let scheme = try? JSONDecoder().decode(ColorSchemeType.self, from: data) {
                return scheme
            }
            return .mood // Default to mood
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                userDefaults.set(data, forKey: colorSchemeKey)
            }
        }
    }
    
    private init() {}
    
    #if os(iOS)
    func calculateLocationColor(from natureScore: Double) -> (red: Double, green: Double, blue: Double) {
        let clampedScore = min(1.0, max(0.0, natureScore))
        
        // City color: Purple (RGB: 0.6, 0.2, 0.8)
        let cityRed: Double = 0.6
        let cityGreen: Double = 0.2
        let cityBlue: Double = 0.8
        
        // Nature color: Green (RGB: 0.2, 0.8, 0.3)
        let natureRed: Double = 0.2
        let natureGreen: Double = 0.8
        let natureBlue: Double = 0.3
        
        // Blend between city and nature
        let red = cityRed + (natureRed - cityRed) * clampedScore
        let green = cityGreen + (natureGreen - cityGreen) * clampedScore
        let blue = cityBlue + (natureBlue - cityBlue) * clampedScore
        
        return (
            red: min(1.0, max(0.0, red)),
            green: min(1.0, max(0.0, green)),
            blue: min(1.0, max(0.0, blue))
        )
    }
    #endif
    
    func updateSymbiotColor(
        symbiot: SymbiotEntity,
        dataManager: DataManaging,
        animated: Bool = true,
        useLiveNatureScore: Bool = false
    ) {
        guard let state = symbiot.state else { return }
        
        let rgb: (red: Double, green: Double, blue: Double)
        
        switch currentScheme {
        case .mood:
            // Mood colors update everywhere when happiness changes
            rgb = MoodColorCalculator.calculateColor(from: state.currentHappiness)
            
        case .location:
            #if os(iOS)
            // Location colors only update from live nature score when actively scanning in AR
            // Otherwise, use stored color or current nature score as fallback
            if useLiveNatureScore {
                // Called from AR view during active scanning
                let natureScore = EnvironmentScanner.shared.natureScore
                rgb = calculateLocationColor(from: natureScore)
            } else {
                // Called from settings or other places - always recalculate from current nature score
                // to ensure the color matches the location scheme, not the previous mood color
                let natureScore = EnvironmentScanner.shared.natureScore
                rgb = calculateLocationColor(from: natureScore)
            }
            #else
            if let appearance = symbiot.appearance {
                rgb = (
                    red: appearance.primaryColorRed,
                    green: appearance.primaryColorGreen,
                    blue: appearance.primaryColorBlue
                )
            } else {
                rgb = (0.5, 0.5, 0.5)
            }
            #endif
        }
        
        if animated {
            withAnimation(.easeInOut(duration: 0.5)) {
                dataManager.updateSymbiotAppearance(
                    symbiot,
                    colorRed: rgb.red,
                    colorGreen: rgb.green,
                    colorBlue: rgb.blue,
                    environmentType: nil
                )
            }
        } else {
            dataManager.updateSymbiotAppearance(
                symbiot,
                colorRed: rgb.red,
                colorGreen: rgb.green,
                colorBlue: rgb.blue,
                environmentType: nil
            )
        }
        
        #if os(iOS)
        // Notify iOS UI that the primary color changed
        NotificationCenter.default.post(name: NSNotification.Name("ColorSchemeChanged"), object: nil)
        
        // Send the new primary color to Apple Watch so its UI can react as well
        let watchConnector: WatchConnecting = DIContainer.shared.resolve()
        watchConnector.sendPrimaryColor(red: rgb.red, green: rgb.green, blue: rgb.blue)
        
        // Update app icon based on scheme
        updateApplicationIcon(
            happiness: symbiot.state?.currentHappiness ?? 50.0,
            natureScore: EnvironmentScanner.shared.natureScore
        )
        #endif
    }
    
    func getCurrentColor(for symbiot: SymbiotEntity) -> Color {
        guard let state = symbiot.state else {
            return Color(red: 0.5, green: 0.5, blue: 0.5)
        }
        
        switch currentScheme {
        case .mood:
            let rgb = MoodColorCalculator.calculateColor(from: state.currentHappiness)
            return Color(red: rgb.red, green: rgb.green, blue: rgb.blue)
            
        case .location:
            // Use stored appearance color, not live nature score
            // The live nature score is only used in AR view for real-time updates
            if let appearance = symbiot.appearance {
                return Color(
                    red: appearance.primaryColorRed,
                    green: appearance.primaryColorGreen,
                    blue: appearance.primaryColorBlue
                )
            }
            return Color(red: 0.5, green: 0.5, blue: 0.5)
        }
    }
    
    func updateApplicationIcon(happiness: Double, natureScore: Double) {
            #if os(iOS)
            guard UIApplication.shared.supportsAlternateIcons else { return }
            
            let targetIconName: String?
            let scheme = currentScheme
            
            print("Updating app icon - Scheme: \(scheme), Happiness: \(happiness), NatureScore: \(natureScore)")
            
            if scheme == .location {
                targetIconName = natureScore > 0.5 ? "AppIcon-Nature" : "AppIcon-City"
                print("Location scheme - Target icon: \(targetIconName ?? "nil")")
            } else {
                // Mood scheme
                if happiness > 70 {
                    targetIconName = "AppIcon-Happy"
                } else if happiness > 40 {
                    targetIconName = "AppIcon-Neutral"
                } else {
                    targetIconName = "AppIcon-Sad"
                }
                print("Mood scheme - Target icon: \(targetIconName ?? "nil") based on happiness: \(happiness)")
            }
            
            let currentIcon = UIApplication.shared.alternateIconName
            print("Current icon: \(currentIcon ?? "default"), Target icon: \(targetIconName ?? "nil")")
            
            if currentIcon != targetIconName {
                DispatchQueue.main.async {
                    UIApplication.shared.setAlternateIconName(targetIconName) { error in
                        if let error = error {
                            print("Error changing icon to \(targetIconName ?? "nil"): \(error.localizedDescription)")
                        } else {
                            print("Icon successfully changed to: \(targetIconName ?? "Primary")")
                        }
                    }
                }
            } else {
                print("Icon already matches target, no change needed")
            }
            #endif
        }
}
