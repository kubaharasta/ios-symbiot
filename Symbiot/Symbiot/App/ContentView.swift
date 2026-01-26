//
//  ContentView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI
import Combine

struct ContentView: View {
    @Environment(SymbiotViewModel.self) private var symbiotViewModel
    @Environment(\.scenePhase) private var scenePhase
    
    @State private var showSettings = false
    #if os(iOS)
    @EnvironmentObject private var colors: ObservableColors
    #endif
    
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
            #if os(iOS)
            .tint(colors.primary)
            #else
            .tint(Colors.primary)
            #endif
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
        .onChange(of: scenePhase) { oldPhase, newPhase in
            if newPhase == .background || newPhase == .inactive {
                symbiotViewModel.saveToDatabase()
                symbiotViewModel.stopHeartbeat()
            } else if newPhase == .active {
                symbiotViewModel.loadFromDatabase()
                symbiotViewModel.startHeartbeat()
            }
        }
    }
    
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
