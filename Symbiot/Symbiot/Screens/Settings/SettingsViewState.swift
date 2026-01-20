//
//  SettingsViewState.swift
//  Symbiot
//
//  Created by Jakub Harašta on 20.01.2026.
//

import Observation
import SwiftUI

@Observable
final class SettingsViewState {
    var allowNotifications: Bool = true
    var hapticsEnabled: Bool = true
    var selectedLanguage: String = "English"
    var selectedColorScheme: String = "Symbiot mood"
    
    var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        return version
    }
}
