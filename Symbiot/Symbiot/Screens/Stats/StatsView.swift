//
//  StatsView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI

struct StatsView: View {
    let onSettingsTap: () -> Void
    
    var body: some View {
        NavigationStack {
            VStack {
                Text("Stats View")
                    .font(.largeTitle)
                Text("Stats and stress graph will go here")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Stats")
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
    StatsView(onSettingsTap: { })
}
