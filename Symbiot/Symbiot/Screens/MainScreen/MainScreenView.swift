//
//  MainScreenView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI

struct MainScreenView: View {
    let onSettingsTap: () -> Void
    @Injected private var dataManager: DataManaging
    @State private var isShowingHelp: Bool = false
    @State private var symbiot: SymbiotEntity?
    
    private var symbiotUIColor: UIColor {
        guard let symbiot = symbiot, let appearance = symbiot.appearance else {
            return UIColor.systemYellow
        }
        return UIColor(
            red: CGFloat(appearance.primaryColorRed),
            green: CGFloat(appearance.primaryColorGreen),
            blue: CGFloat(appearance.primaryColorBlue),
            alpha: 1.0
        )
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Colors.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        ZStack(alignment: .topTrailing) {
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Colors.background)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18)
                                        .fill(.ultraThinMaterial)
                                )
                                .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(Colors.primary.opacity(0.4), lineWidth: 2)
                            )
                            .shadow(color: Colors.primary.opacity(0.4), radius: 10, x: 0, y: 5)
                            
                            // 3D Symbiot bez AR kamery
                            NonARCreatureView(symbiotColor: symbiotUIColor)
                                .clipShape(RoundedRectangle(cornerRadius: 18))
                                .padding(.zero)
                            
                            // Info button
                            Button {
                                withAnimation(.easeOut(duration: 0.2)) {
                                    isShowingHelp = true
                                }
                            } label: {
                                Image(systemName: "info")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundStyle(Colors.Contrast.gray200)
                                    .padding(10)
                                    .background(.ultraThinMaterial)
                                    .clipShape(Circle())
                                    .overlay(
                                        Circle()
                                            .stroke(Colors.primary.opacity(0.4), lineWidth: 1)
                                    )
                            }
                            .padding(12)
                        }
                        .frame(height: 420)
                        .padding(.horizontal)
                        .padding(.top)
                        
                        /*Button("Play") {
                            /* TODO: */
                        }
                        .padding(.horizontal)
                        .buttonStyle(.primary)
                         */
                        SymbiotCard {
                            if let state = symbiot?.state {
                                VStack(spacing: 15) {
                                    ProgressBar(
                                        value: state.currentHunger / 100.0,
                                        color: Colors.Stats.hunger,
                                        icon: "fork.knife"
                                    )
                                    ProgressBar(
                                        value: state.currentEnergy / 100.0,
                                        color: Colors.Stats.energy,
                                        icon: "bolt.fill"
                                    )
                                    ProgressBar(
                                        value: state.currentHappiness / 100.0,
                                        color: Colors.Stats.happiness,
                                        icon: "heart.fill"
                                    )
                                    ProgressBar(
                                        value: state.currentCleanliness / 100.0,
                                        color: Colors.Stats.cleanliness,
                                        icon: "drop.fill"
                                    )
                                }
                            } else {
                                Text("Loading stats...")
                                    .foregroundColor(Colors.Contrast.gray500)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 100)
                    }
                }
                
                if isShowingHelp {
                    HelpOverlay(isPresented: $isShowingHelp, title: "Interact with your Symbiot")
                        .zIndex(1)
                }
            }
            .navigationTitle("Symbiot")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Settings") {
                        onSettingsTap()
                    }
                }
            }
            .onAppear {
                loadSymbiot()
            }
        }
    }
    
    private func loadSymbiot() {
        symbiot = dataManager.fetchSymbiot()
    }
}

private struct HelpOverlay: View {
    @Binding var isPresented: Bool
    var title: LocalizedStringKey
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Colors.background
                .opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.easeOut(duration: 0.2)) { isPresented = false }
                }
            
            VStack(spacing: 16) {
                HStack(spacing: 12) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(Colors.Contrast.gray200)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    
                    Spacer()
                    
                    Button {
                        withAnimation(.easeOut(duration: 0.2)) { isPresented = false }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Colors.Contrast.gray200)
                            .padding(8)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                            .overlay(
                                Circle().stroke(Colors.primary.opacity(0.4), lineWidth: 1)
                            )
                    }
                }
                
                Text("• Drag to rotate • Pinch to zoom • Double‑tap to reset")
                    .font(.footnote)
                    .foregroundColor(Colors.Contrast.gray500)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .padding(16)
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(Colors.primary.opacity(0.4), lineWidth: 2)
            )
            .shadow(color: Colors.primary.opacity(0.35), radius: 20, x: 0, y: 10)
            .padding(.horizontal, 24)
            .padding(.top, 100)
        }
    }
}

#Preview {
    MainScreenView(onSettingsTap: { })
        .preferredColorScheme(.dark)
}
