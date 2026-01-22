//
//  ContentView.swift
//  SymbiotWatch Watch App
//
//  Created by Jakub Harašta on 22.01.2026.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
            TabView {
                MoodView()
                
                WatchStatsView()
                
                WatchActionsView()
                
                WatchSettingsView()
            }
            .tabViewStyle(.verticalPage)
        }
}

#Preview {
    ContentView()
}
