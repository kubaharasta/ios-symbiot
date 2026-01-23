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
    
    func updateSymbiotColor(
        symbiot: SymbiotEntity,
        dataManager: DataManaging,
        animated: Bool = true
    ) {
        guard let state = symbiot.state else { return }
        
        let rgb: (red: Double, green: Double, blue: Double)
        
        switch currentScheme {
        case .mood:
            rgb = MoodColorCalculator.calculateColor(from: state.currentHappiness)
            
        case .location:
            if let appearance = symbiot.appearance {
                rgb = (
                    red: appearance.primaryColorRed,
                    green: appearance.primaryColorGreen,
                    blue: appearance.primaryColorBlue
                )
            } else {
                rgb = (0.5, 0.5, 0.5)
            }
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
}
