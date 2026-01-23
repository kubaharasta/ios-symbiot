//
//  SettingsViewModel.swift
//  Symbiot
//
//  Created by Jakub Harašta on 20.01.2026.
//

import SwiftUI

@Observable
class SettingsViewModel {
    var state: SettingsViewState
    private let colorSchemeManager = ColorSchemeManager.shared
    private let dataManager: DataManaging
    
    init() {
        self.state = SettingsViewState()
        self.dataManager = DIContainer.shared.resolve()
        syncColorSchemeFromManager()
    }
    
    @MainActor
    func updateLanguage(_ language: String) {
        state.selectedLanguage = language
        print("TODO: Changed language to \(language)...")
        // TODO: change language
    }
    
    @MainActor
    func updateColorScheme(_ scheme: String) {
        state.selectedColorScheme = scheme
        
        if let schemeType = ColorSchemeType(rawValue: scheme) {
            colorSchemeManager.currentScheme = schemeType
            
            if let symbiot = dataManager.fetchSymbiot() {
                colorSchemeManager.updateSymbiotColor(
                    symbiot: symbiot,
                    dataManager: dataManager,
                    animated: true
                )
            }
        }
    }
    
    private func syncColorSchemeFromManager() {
        state.selectedColorScheme = colorSchemeManager.currentScheme.rawValue
    }
    
    @MainActor
    func resetAR() {
        print("TODO: Resetting AR Session and Anchors...")
        // TODO: reset AR
    }
    
    @MainActor
    func deleteAllData() {
        print("TODO: Wiping Core Data and UserDefaults...")
        // TODO: delete all data
    }
}
