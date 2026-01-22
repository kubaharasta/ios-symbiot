//
//  WatchStatsView.swift
//  Symbiot
//
//  Created by Jakub Harašta on 22.01.2026.
//

import SwiftUI

struct WatchStatsView: View {
    var body: some View {
        ZStack {
            Colors.background.ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Stats")
                    .font(.caption2.bold())
                    .foregroundColor(Colors.Contrast.gray200)
                
                statItem(icon: "fork.knife", name: "Hunger", value: 0.4, color: Colors.Stats.hunger)
                statItem(icon: "bolt.fill", name: "Energy", value: 0.2, color: Colors.Stats.energy)
                statItem(icon: "face.smiling.inverse", name: "Happiness", value: 0.8, color: Colors.Stats.happiness)
                statItem(icon: "drop.fill", name: "Cleanliness", value: 0.6, color: Colors.Stats.cleanliness)
                
                Spacer()
            }
            .padding(.horizontal)
        }
    }

    private func statItem(icon: String, name: String, value: Double, color: Color) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(Colors.Contrast.gray200)
                .frame(width: 20)
                .padding(.trailing)
            VStack(alignment: .leading, spacing: 2) {
                Text(name).font(.system(size: 10)).foregroundColor(Colors.Contrast.gray200)
                ProgressView(value: value)
                    .tint(color)
            }
        }
        
    }
}

#Preview {
    WatchStatsView()
}
