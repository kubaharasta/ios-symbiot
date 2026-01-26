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
    var allowNotifications: Bool = UserDefaults.standard.object(forKey: "allowNotifications") as? Bool ?? true {
        didSet {
            UserDefaults.standard.set(allowNotifications, forKey: "allowNotifications")
        }
    }
    
    var hapticsEnabled: Bool = UserDefaults.standard.bool(forKey: "hapticsEnabled") {
        didSet {
            UserDefaults.standard.set(hapticsEnabled, forKey: "hapticsEnabled")
        }
    }
    
    var currentLanguageName: String {
        let currentLocale = Locale.current
        let languageCode = currentLocale.language.languageCode?.identifier ?? "en"
        return currentLocale.localizedString(forLanguageCode: languageCode)?.capitalized ?? "English"
    }
    
    var selectedColorScheme: LocalizedStringResource = "Symbiot mood"
    
    var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        return version
    }
}
