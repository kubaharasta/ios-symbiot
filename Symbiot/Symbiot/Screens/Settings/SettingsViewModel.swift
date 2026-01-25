//
//  SettingsViewModel.swift
//  Symbiot
//
//  Created by Jakub Harašta on 20.01.2026.
//

import SwiftUI
import CoreHaptics

@Observable
class SettingsViewModel {
    var state: SettingsViewState
    private let colorSchemeManager = ColorSchemeManager.shared
    private let dataManager: DataManaging
    private let hapticManager: HapticManaging
    
    init() {
        self.state = SettingsViewState()
        self.dataManager = DIContainer.shared.resolve()
        self.hapticManager = DIContainer.shared.resolve()
        
        syncColorSchemeFromManager()
    }
    
    @MainActor
    func openSystemSettings() {
        
        hapticsSelection()
        
        guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else { return }
        
        if UIApplication.shared.canOpenURL(settingsUrl) {
            UIApplication.shared.open(settingsUrl)
        }
    }
    
    @MainActor
    func updateColorScheme(_ scheme: String) {
        state.selectedColorScheme = LocalizedStringResource(stringLiteral: scheme)
        
        hapticsSelection()
        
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
    
    @MainActor
    func toggleNotifications() {
        state.allowNotifications.toggle()
        
        // TODO: turn off/on notifications
        
        // TODO: haptics is always on here ?
        if state.hapticsEnabled {
            hapticsSelection()
        }
    }

    @MainActor
    func toggleHaptics() {
        if state.hapticsEnabled {
            hapticsSelection()
        }
        
        state.hapticsEnabled.toggle()

        if state.hapticsEnabled {
            hapticsSelection()
        }
    }
    
    @MainActor
    func resetAR() {
        hapticsWarning()
        print("TODO: Resetting AR Session and Anchors...")
        // TODO: reset AR
    }
    
    @MainActor
    func deleteAllData() {
        hapticsWarning()
        print("TODO: Wiping Core Data and UserDefaults...")
        // TODO: delete all data
    }
    
    @MainActor
    func hapticsWarning() {
        hapticManager.playWarning()
    }
    
    @MainActor
    func hapticsSelection() {
        hapticManager.playSelection()
    }
}

extension SettingsViewModel {
    private func syncColorSchemeFromManager() {
        let currentRaw = colorSchemeManager.currentScheme.rawValue
        state.selectedColorScheme = LocalizedStringResource(stringLiteral: currentRaw)
    }
}
