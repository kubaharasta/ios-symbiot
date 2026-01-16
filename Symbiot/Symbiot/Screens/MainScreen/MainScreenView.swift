//
//  MainScreenView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI

struct MainScreenView: View {
    let onSettingsTap: () -> Void
    
    var body: some View {
        NavigationStack {
            VStack {
                Text("Main Screen")
                    .font(.largeTitle)
                Text("Main screen content will go here")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Symbiot")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Settings") {
                        onSettingsTap()
                    }
                }
            }
        }
    }
}

#Preview {
    MainScreenView(onSettingsTap: { })
}
