//
//  SettingsView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI

struct SettingsView: View {
    var body: some View {
        VStack {
            Text("Settings View")
                .font(.largeTitle)
            Text("Settings will go here")
                .foregroundColor(.secondary)
        }
        .navigationTitle("Settings")
    }
}

#Preview {
    SettingsView()
}
