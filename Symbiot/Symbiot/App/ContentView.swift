//
//  ContentView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI

struct ContentView: View {
    
    @State private var showSettings = false
    
    var body: some View {
        ZStack {
            TabView {
                MainScreenView(onSettingsTap: { showSettings = true })
                    .tabItem {
                        Label("Home", systemImage: "house")
                    }
                
                ARViewView(onSettingsTap: { showSettings = true })
                    .tabItem {
                        Label("AR", systemImage: "arkit")
                    }
                
                StatsView(onSettingsTap: { showSettings = true })
                    .tabItem {
                        Label("Stats", systemImage: "chart.bar")
                    }
            }
            .tint(Colors.primary)
        }
        .fullScreenCover(isPresented: $showSettings) {
            NavigationStack {
                SettingsView()
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button {
                                showSettings = false
                            } label: {
                                HStack {
                                    Image(systemName: "chevron.left")
                                    Text("Back")
                                }
                            }
                        }
                    }
            }
        }
        
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
