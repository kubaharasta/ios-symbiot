//
//  MoodView.swift
//  Symbiot
//
//  Created by Jakub Harašta on 22.01.2026.
//

import SwiftUI
import CoreData

struct MoodView: View {
    private var dataManager: DataManaging {
        DIContainer.shared.resolve()
    }
    
    @State private var symbiot: SymbiotEntity?
    @State private var refreshTimer: Timer?
    
    private var overallSatisfaction: Double {
        guard let state = symbiot?.state else { return 0.5 }
        
        // Calculate average of all stats (0-100 scale, convert to 0-1)
        let average = (state.currentHunger + state.currentEnergy + state.currentHappiness + state.currentCleanliness) / 4.0
        return average / 100.0
    }
    
    private var mood: String {
        let satisfaction = overallSatisfaction
        
        switch satisfaction {
        case 0.8...1.0:
            return "Very Happy"
        case 0.6..<0.8:
            return "Happy"
        case 0.4..<0.6:
            return "Neutral"
        case 0.2..<0.4:
            return "Sad"
        default:
            return "Very Sad"
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Overall satisfaction")
                    .font(.caption2.bold())
                    .foregroundColor(Colors.Contrast.gray200)
                
                ProgressView(value: overallSatisfaction)
                    .tint(Colors.primary)
            }
            .padding(.horizontal)

            Spacer()

            // Preview symbiota
            WatchSymbiotPreview(
                color: Colors.primary,
                satisfaction: overallSatisfaction
            )
            .frame(width: 100, height: 100)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: Colors.primary.opacity(0.6), radius: 15)

            // Mood based on overall satisfaction
            Text(mood)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Colors.primary)
        }
        .padding(.bottom, 5)
        .onAppear {
            loadSymbiot()
            // Refresh every 1 second to match stats view
            refreshTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                loadSymbiot()
            }
        }
        .onDisappear {
            refreshTimer?.invalidate()
            refreshTimer = nil
        }
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("WatchStatsUpdated"))) { _ in
            // Force immediate reload - refresh context first to get latest data
            DispatchQueue.main.async {
                self.loadSymbiot()
            }
        }
    }
    
    private func loadSymbiot() {
        // Refresh context to get latest changes
        dataManager.context.refreshAllObjects()
        symbiot = dataManager.fetchSymbiot()
    }
}

#if os(watchOS)
private struct WatchSymbiotPreview: View {
    let color: Color
    let satisfaction: Double // 0.0 - 1.0
    
    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height)
            
            ZStack {
                ZStack {
                    // 1. tykadla
                    Group {
                        // levé
                        VStack(spacing: -s * 0.02) {
                            Circle()
                                .fill(color)
                                .frame(width: s * 0.15, height: s * 0.15)
                            Capsule()
                                .fill(color)
                                .frame(width: s * 0.06, height: s * 0.35)
                        }
                        .rotationEffect(.degrees(-20))
                        .offset(x: -s * 0.18, y: -s * 0.35)
                        
                        // pravé
                        VStack(spacing: -s * 0.02) {
                            Circle()
                                .fill(color)
                                .frame(width: s * 0.15, height: s * 0.15)
                            Capsule()
                                .fill(color)
                                .frame(width: s * 0.06, height: s * 0.35)
                        }
                        .rotationEffect(.degrees(20))
                        .offset(x: s * 0.18, y: -s * 0.35)
                    }
                    
                    // hlava
                    Ellipse()
                        .fill(color)
                        .frame(width: s * 0.85, height: s * 0.72)
                    
                    // oči
                    HStack(spacing: s * 0.16) {
                        EyeView(size: s * 0.22)
                        EyeView(size: s * 0.22)
                    }
                    .offset(y: s * 0.02)
                    
                    // pusa
                    mouthView(s: s)
                        .offset(y: s * 0.16)
                }
                .offset(y: s * 0.1)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
    
    private struct EyeView: View {
        let size: CGFloat
        var body: some View {
            ZStack(alignment: .topTrailing) {
                Circle()
                    .fill(.black)
                Circle()
                    .fill(.white.opacity(0.8))
                    .frame(width: size * 0.25)
                    .offset(x: -size * 0.15, y: size * 0.15)
            }
            .frame(width: size, height: size)
        }
    }
    
    @ViewBuilder
    private func mouthView(s: CGFloat) -> some View {
        if satisfaction > 0.6 {
            Ellipse()
                .trim(from: 0, to: 0.5)
                .stroke(Color.black, lineWidth: s * 0.03)
                .frame(width: s * 0.15, height: s * 0.1)
                .rotationEffect(.degrees(0))
        } else if satisfaction > 0.3 {
            Capsule()
                .fill(.black)
                .frame(width: s * 0.1, height: s * 0.03)
        } else {
            Ellipse()
                .trim(from: 0, to: 0.5)
                .stroke(Color.black, lineWidth: s * 0.03)
                .frame(width: s * 0.15, height: s * 0.1)
                .rotationEffect(.degrees(180))
                .offset(y: s * 0.05)
        }
    }
}
#endif
#Preview {
    MoodView()
}
