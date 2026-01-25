//
//  MainScreenView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI
import Combine

struct MainScreenView: View {
    let onSettingsTap: () -> Void
    @Environment(SymbiotViewModel.self) private var viewModel
    @Injected private var dataManager: DataManaging
    @State private var isShowingHelp: Bool = false
    @State private var symbiot: SymbiotEntity?
    #if os(iOS)
    @State private var cancellables = Set<AnyCancellable>()
    #endif
    
    private var symbiotUIColor: UIColor {
        guard let symbiot = symbiot else {
            return UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1.0)
        }
        
        #if os(iOS)
        let color = ColorSchemeManager.shared.getCurrentColor(for: symbiot)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        
        UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return UIColor(red: red, green: green, blue: blue, alpha: 1.0)
        #else
        if let appearance = symbiot.appearance {
            return UIColor(
                red: CGFloat(appearance.primaryColorRed),
                green: CGFloat(appearance.primaryColorGreen),
                blue: CGFloat(appearance.primaryColorBlue),
                alpha: 1.0
            )
        }
        return UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1.0)
        #endif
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
                            VStack(spacing: 15) {
                                ProgressBar(
                                    value: viewModel.displayHunger / 100.0,
                                    color: Colors.Stats.hunger,
                                    icon: "fork.knife"
                                )
                                ProgressBar(
                                    value: viewModel.displayEnergy / 100.0,
                                    color: Colors.Stats.energy,
                                    icon: "bolt.fill"
                                )
                                ProgressBar(
                                    value: viewModel.displayHappiness / 100.0,
                                    color: Colors.Stats.happiness,
                                    icon: "heart.fill"
                                )
                                ProgressBar(
                                    value: viewModel.displayCleanliness / 100.0,
                                    color: Colors.Stats.cleanliness,
                                    icon: "drop.fill"
                                )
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
                viewModel.startHeartbeat()
                #if os(iOS)
                setupColorObservers()
                #endif
            }
            .onDisappear {
                viewModel.stopHeartbeat()
                viewModel.saveToDatabase()
                #if os(iOS)
                cancellables.removeAll()
                #endif
            }
        }
    }
    
    private func loadSymbiot() {
        symbiot = dataManager.fetchSymbiot()
        viewModel.loadFromDatabase()
    }
    
    #if os(iOS)
    private func setupColorObservers() {
        // Observe nature score changes only (for location scheme)
        // The color scheme change is already handled in SettingsViewModel
        let dataManager = self.dataManager
        EnvironmentScanner.shared.natureScoreSubject
            .debounce(for: .milliseconds(1000), scheduler: DispatchQueue.main)
            .sink { [self] (score: Double) in
                // Only update if location scheme is active
                guard ColorSchemeManager.shared.currentScheme == .location,
                      let symbiot = symbiot else { return }
                
                ColorSchemeManager.shared.updateSymbiotColor(
                    symbiot: symbiot,
                    dataManager: dataManager,
                    animated: true
                )
            }
            .store(in: &cancellables)
    }
    #endif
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
