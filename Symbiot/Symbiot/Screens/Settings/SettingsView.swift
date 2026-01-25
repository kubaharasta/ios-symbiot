//
//  SettingsView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI

struct SettingsView: View {
    @State var viewModel = SettingsViewModel()
    
    @State private var activeOverlay: OverlayType? = nil
    #if os(iOS)
    @EnvironmentObject private var colors: ObservableColors
    
    private var primaryColor: Color {
        return colors.primary
    }
    #else
    private var primaryColor: Color {
        return Colors.primary
    }
    #endif
    
    enum OverlayType: Identifiable {
        case backup, terms, deleteConfirmation, resetAR
        var id: Self { self }
    }
    
    var body: some View {
        ZStack {
            Colors.background.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    
                    // MARK: - GENERAL
                    settingsSection(title: "GENERAL") {
                        languageRow
                        Divider().background(Colors.Contrast.gray500)
                        colorSchemeMenu
                    }
                    
                    // MARK: - NOTIFICATIONS
                    settingsSection(title: "NOTIFICATIONS") {
                        notificationToggles
                    }
                    
                    // MARK: - GAME
                    settingsSection(title: "GAME") {
                        Button(action: {
                            activeOverlay = .resetAR
                            viewModel.hapticsWarning()
                        }) {
                            settingsRow(icon: "arrow.counterclockwise", title: "Reset AR", showChevron: true)
                        }
                        Divider().background(Colors.Contrast.gray500)
                        Button(action: { activeOverlay = .backup }) {
                            settingsRow(icon: "cloud.fill", title: "Backup", showChevron: true)
                        }
                    }
                    
                    // MARK: - ABOUT
                    settingsSection(title: "ABOUT") {
                        settingsRow(icon: "number", title: "Version", value: viewModel.state.appVersion, showChevron: false)
                        Divider().background(Colors.Contrast.gray500)
                        Button(action: { activeOverlay = .terms }) {
                            settingsRow(icon: "doc.text.fill", title: "Terms and conditions", showChevron: true)
                        }
                    }
                    
                    // MARK: - ACTIONS
                    Button("Delete all app data") {
                        viewModel.hapticsWarning()
                        activeOverlay = .deleteConfirmation
                    }
                    .buttonStyle(.secondarySymbiot(color: Colors.Functional.delete))
                    .padding(.top, 8)
                }
                .padding()
            }
            overlayManager
        }
        .navigationTitle("Settings")
    }
}

// MARK: - UI Components Extension
private extension SettingsView {
    
    var languageRow: some View {
        Button(action: { viewModel.openSystemSettings() }) {
            settingsRow(
                icon: "globe.fill",
                title: "Language",
                value: viewModel.state.currentLanguageName,
                showChevron: true
            )
        }
    }
    
    var colorSchemeMenu: some View {
        Menu {
            Button("Symbiot mood") { viewModel.updateColorScheme("Symbiot mood") }
            Button("Symbiot location") { viewModel.updateColorScheme("Symbiot location") }
        } label: {
            settingsRow(icon: "paintpalette.fill", title: "Color scheme", value: String(localized: viewModel.state.selectedColorScheme), showChevron: true)
        }
    }
    
    var notificationToggles: some View {
        VStack(spacing: 12) {
            Toggle(isOn: Binding(
                get: { viewModel.state.allowNotifications },
                set: { _ in viewModel.toggleNotifications() }
            )) {
                Label("Allow notifications", systemImage: "bell.fill").foregroundColor(.white)
            }
            .tint(primaryColor)
            
            Divider().background(Colors.Contrast.gray500)
            
            Toggle(isOn: Binding(
                get: { viewModel.state.hapticsEnabled },
                set: { _ in viewModel.toggleHaptics() }
            )) {
                Label("Haptics", systemImage: "hand.tap.fill").foregroundColor(.white)
            }
            .tint(primaryColor)
        }
    }
    
    @ViewBuilder
    var overlayManager: some View {
        SettingsOverlay(
            isPresented: Binding(get: { activeOverlay != nil }, set: { if !$0 { activeOverlay = nil } }),
            title: overlayTitle
        ) {
            VStack(spacing: 20) {
                overlayContent
            }
        }
    }
    
    var overlayTitle: String {
        switch activeOverlay {
        case .backup: return "Backup"
        case .terms: return "Terms"
        case .deleteConfirmation: return "Warning"
        case .resetAR: return "Reset AR"
        default: return ""
        }
    }
    
    @ViewBuilder
    var overlayContent: some View {
        switch activeOverlay {
        case .deleteConfirmation:
            Text("This action will wipe all your progress. This cannot be undone.")
                .font(.subheadline)
                .foregroundColor(Colors.Contrast.gray200)
                .multilineTextAlignment(.center)
            
            Button("CONFIRM DELETE") {
                viewModel.deleteAllData()
                activeOverlay = nil
            }
            .buttonStyle(.primary(color: Colors.Functional.delete))
            
            Button("CANCEL") {
                activeOverlay = nil
            }
            .buttonStyle(.secondarySymbiot)
            
        case .resetAR:
            Text("This will remove Symbiot from his current position in the real world. You will need to scan your surroundings again.")
                .font(.subheadline)
                .foregroundColor(Colors.Contrast.gray200)
                .multilineTextAlignment(.center)
            
            Button("RESET POSITION") {
                viewModel.resetAR()
                activeOverlay = nil
            }
            .buttonStyle(.primary(color: Colors.Functional.delete))
            
            Button("CANCEL") { activeOverlay = nil }
                .buttonStyle(.secondarySymbiot)
            
            
        case .backup, .terms:
            Image(systemName: activeOverlay == .backup ? "icloud.and.arrow.up" : "doc.text")
                .font(.system(size: 40))
                .foregroundColor(primaryColor)
            
            Text("This part will be available later.")
                .font(.subheadline)
                .foregroundColor(Colors.Contrast.gray500)
            
            Button("ACKNOWLEDGE") { activeOverlay = nil }
                .buttonStyle(.primary)
            
        default: EmptyView()
        }
    }
}
    
// MARK: - helper functions
private extension SettingsView {
    
    @ViewBuilder
    private func settingsSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.caption.bold()).foregroundColor(Colors.Contrast.gray500).padding(.leading, 8)
            SymbiotCard { VStack(spacing: 12) { content() } }
        }
    }
    
    @ViewBuilder
    private func settingsRow(icon: String, title: LocalizedStringResource, value: String? = nil, showChevron: Bool) -> some View {
        HStack {
            Label(title, systemImage: icon).foregroundColor(Colors.Contrast.white)
            Spacer()
            if let value = value {
                Text(value).foregroundColor(Colors.Contrast.gray500)
            }
            if showChevron {
                Image(systemName: "chevron.right").font(.caption2.bold()).foregroundColor(primaryColor)
            }
        }
        .padding(.vertical, 4)
    }

}


#Preview {
    NavigationStack {
        SettingsView()
            .preferredColorScheme(.dark)
            .environmentObject(ObservableColors.shared)
    }
}
