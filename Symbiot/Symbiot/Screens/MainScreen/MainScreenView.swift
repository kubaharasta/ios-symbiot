//
//  MainScreenView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI

struct MainScreenView: View {
    @State private var showSettings = false
    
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
                        showSettings = true
                    }
                }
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
}

#Preview {
    MainScreenView()
}
