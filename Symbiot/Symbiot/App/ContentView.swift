//
//  ContentView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            MainScreenView()
                .tabItem {
                    Label("Home", systemImage: "house")
                }
            
            ARViewView()
                .tabItem {
                    Label("AR", systemImage: "arkit")
                }
            
            StatsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar")
                }
        }
    }
}

#Preview {
    ContentView()
}
