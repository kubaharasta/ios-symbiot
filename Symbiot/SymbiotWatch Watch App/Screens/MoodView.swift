//
//  MoodView.swift
//  Symbiot
//
//  Created by Jakub Harašta on 22.01.2026.
//

import SwiftUI

struct MoodView: View {
    @State private var overallSatisfaction: Double = 0.75
    @State private var mood: String = "Happy"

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

            Spacer(minLength: 0)

            // Tady pak staticky náhled Symbiota
            Image(systemName: "teddybear.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 90, height: 90)
                .foregroundStyle(Colors.primary)
                .shadow(color: Colors.primary.opacity(0.6), radius: 15)
            
            Spacer(minLength: 0)
            
            // Podle overallSatisfaction
            Text(mood)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(Colors.primary)
        }
        .padding(.bottom, 5)
    }
}

#Preview {
    MoodView()
}
