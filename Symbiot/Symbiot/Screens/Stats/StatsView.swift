//
//  StatsView.swift
//  Symbiot
//
//  Created by Michaela Masárová on 15/01/2026.
//

import SwiftUI
import Combine
import Charts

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
        case history = "History"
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
                        
                        /* ********** DEBUG button ********** */
                        Button("DEBUG: force high stress") {
                            viewModel.debug_forceHighStress()
                        }
                        .buttonStyle(.primary(color: Colors.Functional.pink))
                        .padding(.horizontal)
                        /* ********************************** */
                        
                        // Tab navigation
                        HStack(spacing: 0) {
                            ForEach(StatsTab.allCases, id: \.self) { tab in
                                Button {
                                    withAnimation {
                                        selectedTab = tab
                                        viewModel.hapticsSelection()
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
                            case .history:
                                HistoryTabView()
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

// MARK: - History Tab View
struct HistoryTabView: View {
    @Injected private var dataManager: DataManaging
    @Environment(SymbiotViewModel.self) private var viewModel
    
    @State private var snapshots: [StatSnapshotEntity] = []
    @State private var selectedRange: TimeRange = .day24h
    @State private var selectedMetric: MetricType = .stress
    
    enum TimeRange: String, CaseIterable {
        case hour1h = "Last 1h"
        case day24h = "Last 24h"
        case week = "Last Week"
        case month = "Last Month"
        
        var days: Double {
            switch self {
            case .hour1h: return 1.0 / 24.0
            case .day24h: return 1
            case .week: return 7
            case .month: return 30
            }
        }
    }
    
    enum MetricType: String, CaseIterable {
        case stress = "Stress"
        case hunger = "Hunger"
        case energy = "Energy"
        case happiness = "Happiness"
        case cleanliness = "Cleanliness"
        
        var color: Color {
            switch self {
            case .stress: return Colors.primary
            case .hunger: return Colors.Stats.hunger
            case .energy: return Colors.Stats.energy
            case .happiness: return Colors.Stats.happiness
            case .cleanliness: return Colors.Stats.cleanliness
            }
        }
    }
    
    private func loadSnapshots() {
        if let symbiot = dataManager.fetchSymbiot() {
            let daysToFetch = Int(ceil(selectedRange.days))
            let allSnapshots = dataManager.getStatSnapshots(lastDays: daysToFetch, for: symbiot)
            
            let cutoff = Date().addingTimeInterval(-selectedRange.days * 24 * 3600)
            self.snapshots = allSnapshots
                .filter { ($0.timestamp ?? .distantPast) >= cutoff }
                .sorted { ($0.timestamp ?? .distantPast) < ($1.timestamp ?? .distantPast) }
        }
    }
    
    private func getValue(for snap: StatSnapshotEntity) -> Double {
        switch selectedMetric {
        case .stress: return snap.calculatedStress
        case .hunger: return snap.hunger
        case .energy: return snap.energy
        case .happiness: return snap.happiness
        case .cleanliness: return snap.cleanliness
        }
    }
    
    var body: some View {
        SymbiotCard {
            VStack(alignment: .leading, spacing: 16) {
                Text("History")
                    .font(.headline)
                    .foregroundColor(Colors.Contrast.gray200)
                    .frame(maxWidth: .infinity, alignment: .center)
                

                HStack {
                    Menu {
                        ForEach(MetricType.allCases, id: \.self) { metric in
                            Button(metric.rawValue) {
                                withAnimation {
                                    selectedMetric = metric
                                    viewModel.hapticsSelection()
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(selectedMetric.rawValue)
                                .font(.headline)
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12, weight: .bold))
                        }
                        .foregroundColor(Colors.Contrast.gray200)
                    }
                    
                    Spacer()
                    
                    Menu {
                        ForEach(TimeRange.allCases, id: \.self) { range in
                            Button(range.rawValue) {
                                withAnimation {
                                    selectedRange = range
                                    viewModel.hapticsSelection()
                                    loadSnapshots()
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(selectedRange.rawValue)
                                .font(.caption.bold())
                            Image(systemName: "clock.fill")
                                .font(.system(size: 10))
                        }
                        .foregroundColor(selectedMetric.color)
                        .padding(.vertical, 4)
                        .padding(.horizontal, 8)
                        .background(selectedMetric.color.opacity(0.1))
                        .clipShape(Capsule())
                    }
                }
                
                if snapshots.count < 2 {
                    VStack(spacing: 12) {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .font(.largeTitle)
                            .foregroundColor(Colors.Contrast.gray500)
                        Text("Not enough data for \(selectedRange.rawValue.lowercased())")
                            .font(.subheadline)
                            .foregroundColor(Colors.Contrast.gray500)
                    }
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                } else {
                    Chart {
                        ForEach(snapshots) { snap in
                            let date = snap.timestamp ?? Date()
                            let val = getValue(for: snap)
                            
                            LineMark(
                                x: .value("Time", date),
                                y: .value(selectedMetric.rawValue, val)
                            )
                            .interpolationMethod(.catmullRom)
                            .foregroundStyle(selectedMetric.color)
                            
                            AreaMark(
                                x: .value("Time", date),
                                y: .value(selectedMetric.rawValue, val)
                            )
                            .interpolationMethod(.catmullRom)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [selectedMetric.color.opacity(0.3), .clear],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        }
                    }
                    .frame(height: 180)
                    .chartYScale(domain: 0...100)
                    .chartXScale(domain: Date().addingTimeInterval(-selectedRange.days * 24 * 3600)...Date())
                    .chartXAxis {
                        switch selectedRange {
                            case .hour1h:
                                AxisMarks(values: .stride(by: .minute, count: 15)) { value in
                                    AxisGridLine().foregroundStyle(Colors.Contrast.gray500.opacity(0.1))
                                    AxisValueLabel(format: .dateTime.hour(.twoDigits(amPM: .omitted)).minute())
                                }
                            case .day24h:
                                AxisMarks(preset: .aligned, values: .stride(by: .hour, count: 6)) { value in
                                    AxisGridLine().foregroundStyle(Colors.Contrast.gray500.opacity(0.1))
                                    AxisValueLabel(format: .dateTime.hour(.twoDigits(amPM: .omitted)).minute())
                                }
                            case .week, .month:
                                AxisMarks(values: .stride(by: .day, count: selectedRange == .week ? 1 : 7)) { value in
                                    AxisGridLine().foregroundStyle(Colors.Contrast.gray500.opacity(0.1))
                                    AxisValueLabel(format: .dateTime.day().month())
                                }
                            }
                    }
                    .chartYAxis {
                        AxisMarks(position: .leading) { _ in
                            AxisValueLabel()
                            AxisGridLine().foregroundStyle(Colors.Contrast.gray500.opacity(0.1))
                        }
                    }
                }
            }
            .padding()
        }
        .onAppear {
            loadSnapshots()
        }
        .onChange(of: viewModel.refreshToken) {
            loadSnapshots()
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
