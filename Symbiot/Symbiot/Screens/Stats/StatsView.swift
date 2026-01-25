//
//  StatsView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI
import Combine

struct StatsView: View {
    let onSettingsTap: () -> Void
    @Environment(SymbiotViewModel.self) private var viewModel
    @Injected private var dataManager: DataManaging
    
    @State private var selectedTab: StatsTab = .environment
    #if os(iOS)
    @EnvironmentObject private var colors: ObservableColors
    
    private var primaryColor: Color {
        return colors.primary
    }
    #else
    private var primaryColor: Color {
        return Colors.primary
    }
    #endif
    
    enum StatsTab: String, CaseIterable {
        case environment = "Environment"
        case stress = "Stress"
        case dna = "DNA"
    }
    
    private var currentStress: Double {
        StressCalculator.calculateStress(
            hunger: viewModel.displayHunger,
            energy: viewModel.displayEnergy,
            happiness: viewModel.displayHappiness,
            cleanliness: viewModel.displayCleanliness
        )
    }
    
    private var stressLevel: String {
        if currentStress < 30 {
            return "Low"
        } else if currentStress < 70 {
            return "Medium"
        } else {
            return "High"
        }
    }
    
    private var moodLevel: String {
        if viewModel.displayHappiness >= 80 {
            return "Happy"
        } else if viewModel.displayHappiness >= 50 {
            return "Neutral"
        } else {
            return "Sad"
        }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Colors.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Top section: Four small stat cards
                        HStack(spacing: 12) {
                            StatMiniCard(
                                icon: "fork.knife",
                                value: viewModel.displayHunger,
                                color: Colors.Stats.hunger,
                                showWarning: viewModel.displayHunger < 30
                            )
                            
                            StatMiniCard(
                                icon: "bolt.fill",
                                value: viewModel.displayEnergy,
                                color: Colors.Stats.energy,
                                showWarning: viewModel.displayEnergy < 30
                            )
                            
                            StatMiniCard(
                                icon: "heart.fill",
                                value: viewModel.displayHappiness,
                                color: Colors.Stats.happiness,
                                showWarning: false
                            )
                            
                            StatMiniCard(
                                icon: "drop.fill",
                                value: viewModel.displayCleanliness,
                                color: Colors.Stats.cleanliness,
                                showWarning: false
                            )
                        }
                        .padding(.horizontal)
                        
                        // Middle section: Stress and Mood cards
                        HStack(spacing: 12) {
                            StressCard(
                                stress: currentStress,
                                level: stressLevel
                            )
                            
                            MoodCard(
                                happiness: viewModel.displayHappiness,
                                level: moodLevel
                            )
                        }
                        .padding(.horizontal)
                        
                        // Tab navigation
                        HStack(spacing: 0) {
                            ForEach(StatsTab.allCases, id: \.self) { tab in
                                Button {
                                    withAnimation {
                                        selectedTab = tab
                                    }
                                } label: {
                                    Text(tab.rawValue)
                                        .font(.subheadline.bold())
                                        .foregroundColor(selectedTab == tab ? primaryColor : Colors.Contrast.gray500)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 12)
                                        .background(
                                            selectedTab == tab ? primaryColor.opacity(0.1) : Color.clear
                                        )
                                }
                            }
                        }
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal)
                        
                        // Bottom content area (changes based on selected tab)
                        Group {
                            switch selectedTab {
                            case .environment:
                                EnvironmentTabView()
                            case .stress:
                                StressTabView()
                            case .dna:
                                DNATabView()
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                    }
                    .padding(.top)
                }
            }
            .navigationTitle("Stats")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Settings") {
                        onSettingsTap()
                    }
                }
            }
        }
    }
}

// MARK: - Mini Stat Card
struct StatMiniCard: View {
    let icon: String
    let value: Double
    let color: Color
    let showWarning: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 44, height: 44)
                
                if showWarning {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.red)
                        .font(.system(size: 16))
                } else {
                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.system(size: 18))
                }
            }
            
            Text("\(Int(value))%")
                .font(.caption.bold())
                .foregroundColor(Colors.Contrast.gray200)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Stress Card
struct StressCard: View {
    let stress: Double
    let level: String
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(stress < 30 ? Color.green.opacity(0.2) : stress < 70 ? Color.orange.opacity(0.2) : Color.red.opacity(0.2))
                    .frame(width: 60, height: 60)
                
                Image(systemName: "exclamationmark.circle.fill")
                    .foregroundColor(stress < 30 ? .green : stress < 70 ? .orange : .red)
                    .font(.system(size: 28))
            }
            
            VStack(spacing: 4) {
                Text("Stress")
                    .font(.headline)
                    .foregroundColor(Colors.Contrast.gray200)
                
                Text("\(level) (\(Int(stress))%)")
                    .font(.subheadline)
                    .foregroundColor(Colors.Contrast.gray500)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Mood Card
struct MoodCard: View {
    let happiness: Double
    let level: String
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(happiness >= 80 ? Color.green.opacity(0.2) : happiness >= 50 ? Color.yellow.opacity(0.2) : Color.blue.opacity(0.2))
                    .frame(width: 60, height: 60)
                
                Image(systemName: happiness >= 80 ? "face.smiling.fill" : happiness >= 50 ? "face.smiling" : "face.dashed")
                    .foregroundColor(happiness >= 80 ? .green : happiness >= 50 ? .yellow : .blue)
                    .font(.system(size: 28))
            }
            
            VStack(spacing: 4) {
                Text("Mood")
                    .font(.headline)
                    .foregroundColor(Colors.Contrast.gray200)
                
                Text(level)
                    .font(.subheadline)
                    .foregroundColor(Colors.Contrast.gray500)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Environment Tab View
struct EnvironmentTabView: View {
    #if os(iOS)
    @State private var natureScore: Double = 0.5
    
    var body: some View {
        SymbiotCard {
            VStack(spacing: 16) {
                Text("Environment Distribution")
                    .font(.headline)
                    .foregroundColor(Colors.Contrast.gray200)
                                
                HStack {
                    
                    let naturePercent = Int(round(natureScore * 100))
                    let cityPercent = 100 - naturePercent
                    
                    VStack {
                        Text("\(naturePercent)%")
                            .font(.title3.bold())
                            .foregroundColor(Colors.Environment.nature)
                        Text("NATURE")
                            .font(.caption2.bold())
                            .foregroundColor(Colors.Contrast.gray200)
                    }
                    
                    Spacer()
                    
                    ZStack {
                        Circle()
                            .trim(from: 0, to: CGFloat(1.0 - natureScore))
                            .stroke(Colors.Environment.city, lineWidth: 20)
                            .frame(width: 150, height: 150)
                            .rotationEffect(.degrees(-90))
                        
                        Circle()
                            .trim(from: CGFloat(1.0 - natureScore), to: 1.0)
                            .stroke(Colors.Environment.nature, lineWidth: 20)
                            .frame(width: 150, height: 150)
                            .rotationEffect(.degrees(-90))
                        
                        let isNatureDominant = natureScore > 0.5
                        let dominantTitle = isNatureDominant ? "NATURE" : "CITY"
                        let dominantColor = isNatureDominant ? Colors.Environment.nature : Colors.Environment.city
                        
                        Text(dominantTitle)
                            .font(.title2.bold())
                            .foregroundColor(dominantColor)
                    }
                    
                    Spacer()
                    
                    VStack {
                        Text("\(cityPercent)%")
                            .font(.title3.bold())
                            .foregroundColor(Colors.Environment.city)
                        Text("CITY")
                            .font(.caption2.bold())
                            .foregroundColor(Colors.Contrast.gray200)
                    }
                }
                .padding(.vertical, 20)
            }
            .frame(maxWidth: .infinity)
            .padding()
        }
        .onAppear {
            // Only read the stored value, don't observe live changes
            // The nature score should only update when actively scanning in AR
            natureScore = EnvironmentScanner.shared.natureScore
        }
    }
    #else
    var body: some View {
        SymbiotCard {
            Text("Environment data not available on watchOS")
                .foregroundColor(Colors.Contrast.gray500)
        }
    }
    #endif
}

// MARK: - Stress Tab View
struct StressTabView: View {
    @Injected private var dataManager: DataManaging
    
    var body: some View {
        SymbiotCard {
            VStack(spacing: 16) {
                Text("Stress Level Over Time")
                    .font(.headline)
                    .foregroundColor(Colors.Contrast.gray200)
                
                // Line graph placeholder
                VStack(alignment: .leading, spacing: 8) {
                    // Y-axis labels
                    HStack {
                        VStack(alignment: .leading, spacing: 40) {
                            Text("100")
                            Text("50")
                            Text("0")
                        }
                        .font(.caption)
                        .foregroundColor(Colors.Contrast.gray500)
                        
                        // Graph area placeholder
                        Rectangle()
                            .fill(Color.red.opacity(0.3))
                            .frame(height: 120)
                            .overlay(
                                Text("Stress graph will be implemented here")
                                    .font(.caption)
                                    .foregroundColor(Colors.Contrast.gray500)
                            )
                    }
                    
                    // X-axis labels
                    HStack {
                        Spacer()
                        Text("30. 10.")
                            .font(.caption)
                            .foregroundColor(Colors.Contrast.gray500)
                        Spacer()
                        Text("9. 11.")
                            .font(.caption)
                            .foregroundColor(Colors.Contrast.gray500)
                        Spacer()
                        Text("19. 11.")
                            .font(.caption)
                            .foregroundColor(Colors.Contrast.gray500)
                        Spacer()
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
        }
    }
}

// MARK: - DNA Tab View
struct DNATabView: View {
    
    #if os(iOS)
    @State private var natureScore: Double = EnvironmentScanner.shared.natureScore
    #else
    @State private var natureScore: Double = 0.5
    #endif
    
    var body: some View {
        SymbiotCard {
            VStack(spacing: 16) {
                Text("DNA Structure")
                    .font(.headline)
                    .foregroundColor(Colors.Contrast.gray200)
                
                // DNA helix
                DNAHelix(natureScore: natureScore)
                    .padding(.vertical, 20)
                
                HStack(spacing: 40) {
                    
                    let naturePercent = Int(round(natureScore * 100))
                    let cityPercent = 100 - naturePercent
                    
                    VStack {
                        Text("\(naturePercent)%")
                            .font(.title3.bold())
                            .foregroundColor(Colors.Environment.nature)
                        Text("NATURE")
                            .font(.caption2.bold())
                            .foregroundColor(Colors.Contrast.gray200)
                    }
                    
                    VStack {
                        Text("\(cityPercent)%")
                            .font(.title3.bold())
                            .foregroundColor(Colors.Environment.city)
                        Text("CITY")
                            .font(.caption2.bold())
                            .foregroundColor(Colors.Contrast.gray200)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
        }
        .onAppear {
            #if os(iOS)
            natureScore = EnvironmentScanner.shared.natureScore
            #endif
        }
    }
}

#Preview {
    StatsView(onSettingsTap: { })
        .preferredColorScheme(.dark)
        .environment(SymbiotViewModel(dataManager: DIContainer.shared.resolve()))
        #if os(iOS)
        .environmentObject(ObservableColors.shared)
        #endif
}
