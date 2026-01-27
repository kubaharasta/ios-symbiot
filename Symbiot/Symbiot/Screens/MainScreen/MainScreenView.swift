//
//  MainScreenView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI
import Combine

enum CreatureVisualState {
    case sleeping
    case crying
    case happy
    case neutral
    case sad
}

struct MainScreenView: View {
    let onSettingsTap: () -> Void
    @Environment(SymbiotViewModel.self) private var viewModel
    @Injected private var dataManager: DataManaging
    @State private var isShowingHelp: Bool = false
    @State private var symbiot: SymbiotEntity?
    #if os(iOS)
    @EnvironmentObject private var colors: ObservableColors
    @State private var cancellables = Set<AnyCancellable>()
    #endif
    
    private var moodExpression: CreatureEntity.Expression {
        if viewModel.isSleeping { return .neutral }   // nebo nech poslední, jak chceš

        let happiness = viewModel.displayHappiness
        if happiness >= 70 { return .happy }
        if happiness < 35 { return .sad }
        return .neutral
    }
    
    private var primaryColor: Color {
        #if os(iOS)
        return colors.primary
        #else
        return Colors.primary
        #endif
    }
    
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
                                .stroke(primaryColor.opacity(0.4), lineWidth: 2)
                            )
                            .shadow(color: primaryColor.opacity(0.4), radius: 10, x: 0, y: 5)
                            
                            // 3D Symbiot bez AR kamery
                            NonARCreatureView(visualState: creatureVisualState(), symbiotColor: symbiotUIColor)
                                .clipShape(RoundedRectangle(cornerRadius: 18))
                                .padding(.zero)
                            
                            // Info button
                            Button {
                                withAnimation(.easeOut(duration: 0.2)) {
                                    isShowingHelp = true
                                    viewModel.hapticsSelection()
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
                                            .stroke(primaryColor.opacity(0.4), lineWidth: 1)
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
                // viewModel.startHeartbeat() // to už je řešeno v SymbiotApp
                #if os(iOS)
                setupColorObservers()
                #endif
            }
            .onDisappear {
                // viewModel.stopHeartbeat() // to už je řešeno v SymbiotApp
                viewModel.saveToDatabase()
                #if os(iOS)
                cancellables.removeAll()
                #endif
            }
            
        }
    }
    
    

    private func creatureVisualState() -> CreatureVisualState {
        if viewModel.isSleeping {
            return .sleeping
        }

        if viewModel.displayHunger <= 25 {
            return .crying
        }

        if viewModel.displayHappiness >= 65 {
            return .happy
        } else if viewModel.displayHappiness <= 30 {
            return .sad
        } else {
            return .neutral
        }
    }

    
    private func loadSymbiot() {
        symbiot = dataManager.fetchSymbiot()
        viewModel.loadFromDatabase()
    }
    
    #if os(iOS)
    private func setupColorObservers() {
        // No need to observe nature score changes on main screen
        // The color is stored in CoreData and only updates when:
        // 1. User changes color scheme in settings (handled by SettingsViewModel)
        // 2. AR view updates the color based on environment (saved to CoreData)
        // The main screen should display the stored color, not live updates
    }
    #endif
}

private struct HelpOverlay: View {
    @Binding var isPresented: Bool
    var title: LocalizedStringKey
    #if os(iOS)
    @EnvironmentObject private var colors: ObservableColors
    
    @Environment(SymbiotViewModel.self) private var viewModel
    
    private var primaryColor: Color {
        return colors.primary
    }
    #else
    private var primaryColor: Color {
        return Colors.primary
    }
    #endif
    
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
                        withAnimation(.easeOut(duration: 0.2)) {
                            isPresented = false
                            viewModel.hapticsSelection()
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Colors.Contrast.gray200)
                            .padding(8)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                            .overlay(
                                Circle().stroke(primaryColor.opacity(0.4), lineWidth: 1)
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
                    .stroke(primaryColor.opacity(0.4), lineWidth: 2)
            )
            .shadow(color: primaryColor.opacity(0.35), radius: 20, x: 0, y: 10)
            .padding(.horizontal, 24)
            .padding(.top, 100)
        }
    }
    

    
}

#Preview {
    MainScreenView(onSettingsTap: { })
        .preferredColorScheme(.dark)
}
