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
    
    init() {
        self.state = SettingsViewState()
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
        print("TODO: Changed color scheme to \(scheme)...")
        // TODO: change color scheme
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
