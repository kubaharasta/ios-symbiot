//
//  ProgressBar.swift
//  Symbiot
//
//  Created by Jakub Harašta on 20.01.2026.
//

import SwiftUI

struct ProgressBar: View {
    var value: Double // 0.0 to 1.0
    var color: Color
    var icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.system(size: 14, weight: .bold))
                .shadow(color: color.opacity(0.8), radius: 4)
                .frame(width: 20)
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // background
                    Capsule()
                        .fill(Colors.Contrast.gray800.opacity(0.4))
                        .frame(height: 8)
                    
                    // filled part
                    Capsule()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    color.opacity(0.4),
                                    color
                                ]),
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * CGFloat(value), height: 8)
                        .shadow(color: color.opacity(0.6), radius: 6, x: 0, y: 0)
                        .overlay(
                            Capsule()
                                .stroke(Colors.Contrast.white.opacity(0.5), lineWidth: 1)
                                .offset(y: -1)
                                .mask(Capsule())
                        )
                }
            }
            .frame(height: 8)
            
            Text("\(Int(value * 100))%")
                .font(.caption2)
                .foregroundColor(Colors.Contrast.gray200)
                .frame(width: 30, alignment: .trailing)
        }
    }
}

#Preview {
    ZStack {
        Colors.background.ignoresSafeArea()
        
        VStack(spacing: 20) {
            SymbiotCard {
                VStack(spacing: 15) {
                    ProgressBar(value: 0.75, color: Colors.Stats.hunger, icon: "fork.knife")
                    ProgressBar(value: 0.40, color: Colors.Stats.energy, icon: "bolt.fill")
                    ProgressBar(value: 0.90, color: Colors.Stats.cleanliness, icon: "drop.fill")
                }
            }
            
            SymbiotCard {
                HStack(spacing: 15) {
                    ProgressBar(value: 0.75, color: Colors.Stats.hunger, icon: "fork.knife")
                    ProgressBar(value: 0.40, color: Colors.Stats.energy, icon: "bolt.fill")
                }
            }
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}
