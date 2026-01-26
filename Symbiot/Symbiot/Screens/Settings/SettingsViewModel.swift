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
    private let notificationManager: NotificationManaging
    
    init() {
        self.state = SettingsViewState()
        self.dataManager = DIContainer.shared.resolve()
        self.hapticManager = DIContainer.shared.resolve()
        self.notificationManager = DIContainer.shared.resolve()
        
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
            
        if state.allowNotifications {
            Task {
                let granted = await notificationManager.requestAuthorization()
                
                if granted {
                    notificationManager.sendConfirmationNotification()
                    // Objeví se po 5 sekundách, pokud je aplikace zavřená anebo na ploše, takhle spíš jen na ukázku
                }
            }
        } else {
            notificationManager.cancelAllNotifications()
        }
        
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
        
        // Resetujeme uloženou pozici a typ prostředí v Core Data
        if let symbiot = dataManager.fetchSymbiot(), let appearance = symbiot.appearance {
            appearance.lastEnvironmentCheckAt = nil
            dataManager.saveSymbiot(symbiot)
        }
        
        // Odeslání signálu do ARView, aby odstranil kotvy a restartoval session
        NotificationCenter.default.post(name: NSNotification.Name("ResetARSession"), object: nil)
        
        print("🚀 AR Session reset signal sent.")
    }
    
    @MainActor
    func deleteAllData() {
        hapticsWarning()
        dataManager.deleteData()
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
