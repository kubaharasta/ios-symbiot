//
//  ARView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI

struct ARView: View {
    @State private var showSettings = false
    
    var body: some View {
        NavigationStack {
            VStack {
                Text("AR View")
                    .font(.largeTitle)
                Text("ARKit/RealityKit will go here")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("Symbiot AR")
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
    ARView()
}
