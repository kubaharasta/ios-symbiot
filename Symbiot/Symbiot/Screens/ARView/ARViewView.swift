//
//  ARView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI

struct ARViewView: View { //Tohle je restartovaný, ale jinak mi pak blbne ARview metoda takže womp womp
    @State private var showSettings = false
    
    @StateObject private var viewModel = ARViewModel()
    
    @State private var arRestartToken = UUID()

    
    var body: some View {
        NavigationStack {
            VStack {
                //TADY ODKAZ NA ARVIEWCONTAINER
                ZStack {
                    ARViewContainer(viewModel: viewModel)
                        .id(arRestartToken)
                        .ignoresSafeArea()

                    VStack {
                        Spacer()
                        VStack{
                            Text("Debug tlačítka pro test funkcí Symbiota")
                            HStack(spacing: 20) {
                                Button("Wave") {
                                    viewModel.creature?.waveRightHand()
                                }

                                Button("Jump") {
                                    viewModel.creature?.playJumpAnimation()
                                }

                                Button("Blue") {
                                    viewModel.creature?.setColor(.blue)
                                }
                                Button("Reset") {
                                    // zahoď referenci na starého tvora (ať nevoláš metody na entity, která už není ve scéně)
                                    viewModel.creature = nil
                                    
                                    // vynutí nový ARViewContainer = nová ARSession = znovu plane detection
                                    arRestartToken = UUID()
                                }

                            }
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(14)
                        .padding()
                    }
                }
            }
            //.navigationTitle("Symbiot AR")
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

