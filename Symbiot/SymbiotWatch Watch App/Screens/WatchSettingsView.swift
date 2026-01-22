//
//  WatchSettingsView.swift
//  Symbiot
//
//  Created by Jakub Harašta on 22.01.2026.
//

import SwiftUI

struct WatchSettingsView: View {
    @State private var notifications = true
    @State private var haptics = true
    
    var body: some View {
        ZStack {
            Colors.background.ignoresSafeArea()
            List {
                Section(header: Text("Settings")) {
                    Toggle("Notifications", isOn: $notifications)
                        .tint(Colors.primary)
                    
                    Toggle("Haptics", isOn: $haptics)
                        .tint(Colors.primary)
                }
                
                Button(action: {}) {
                    HStack {
                        Text("Sync with iPhone")
                        Spacer()
                        Image(systemName: "arrow.triangle.2.circlepath")
                    }
                }
                .foregroundColor(Colors.primary)
            }
            .listStyle(.carousel)
        }
    }
}

#Preview {
    WatchSettingsView()
}
