//
//  WatchSettingsView.swift
//  Symbiot
//
//  Created by Jakub Harašta on 22.01.2026.
//

import SwiftUI

struct WatchSettingsView: View {
    @AppStorage("watchNotificationsEnabled") private var notifications = true
    @AppStorage("watchHapticsEnabled") private var haptics = true
    
    var body: some View {
        ZStack {
            Colors.background.ignoresSafeArea()
            
            VStack(spacing: 10) {
                HStack {
                    Text("Settings")
                        .font(.caption2.bold())
                        .foregroundColor(Colors.Contrast.gray200)
                    Spacer()
                }
                
                VStack(spacing: 8) {
                    Toggle("Notifications", isOn: $notifications)
                        .tint(Colors.primary)
                    
                    Divider()
                    
                    Toggle("Haptics", isOn: $haptics)
                        .tint(Colors.primary)
                }
                .padding(8)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Colors.primary.opacity(0.6), lineWidth: 1.5)
                )
                .shadow(color: Colors.primary.opacity(0.6), radius: 4)
                
                Spacer()
            }
            .padding(.horizontal)
        }
    }
}

#Preview {
    WatchSettingsView()
}
