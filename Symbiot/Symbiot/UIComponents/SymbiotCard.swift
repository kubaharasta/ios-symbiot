//
//  SymbiotCard.swift
//  Symbiot
//
//  Created by Jakub Harašta on 20.01.2026.
//

import SwiftUI

struct SymbiotCard<Content: View>: View {
    let content: Content
    var accentColor: Color?
    #if os(iOS)
    @EnvironmentObject private var colors: ObservableColors
    #endif

    init(accentColor: Color? = nil, @ViewBuilder content: () -> Content) {
            self.accentColor = accentColor
            self.content = content()
        }
    
    private var effectiveAccentColor: Color {
        #if os(iOS)
        return accentColor ?? colors.primary
        #else
        return accentColor ?? Colors.primary
        #endif
    }

    var body: some View {
        content
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(effectiveAccentColor.opacity(0.4), lineWidth: 2)
            )
            .shadow(color: effectiveAccentColor.opacity(0.4), radius: 10, x: 0, y: 5)
    }
}

#Preview {
    ZStack {
        Colors.background.ignoresSafeArea()
        
        /*
        Circle()
            .fill(Colors.secondary.opacity(0.2))
            .frame(width: 400)
            .blur(radius: 50)
        */
        /*
        Circle()
            .fill(Colors.primary.opacity(0.2))
            .frame(width: 400)
            .blur(radius: 50)
        */
        
        VStack(spacing: 20) {
            
            // status
            SymbiotCard {
                VStack(alignment: .leading, spacing: 8) {
                    Label("Status", systemImage: "bolt.fill")
                        .foregroundColor(Colors.primary)
                        .font(.headline)
                    Text("The Symbiot is in optimal condition.")
                        .foregroundColor(Colors.Contrast.gray200)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            // stats on HStack
            HStack(spacing: 20) {
                SymbiotCard(accentColor: Colors.Stats.happiness) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Happiness")
                                .font(.subheadline)
                                .foregroundColor(Colors.Contrast.gray500)
                            Text("96 %")
                                .font(.title2).bold()
                                .foregroundColor(Colors.Stats.happiness)
                        }
                        Spacer()
                    }
                }
                
                SymbiotCard(accentColor: Colors.Stats.energy) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Energy")
                                .font(.subheadline)
                                .foregroundColor(Colors.Contrast.gray500)
                            Text("89 %")
                                .font(.title2).bold()
                                .foregroundColor(Colors.Stats.energy)
                        }
                        Spacer()
                    }
                }
            }
            
            
            // hunger warning
            SymbiotCard(accentColor: Colors.Stats.hunger) {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(Colors.Stats.hunger)
                    Text("Low energy level!")
                        .foregroundColor(Colors.Contrast.white)
                }
            }
        }
        .padding()
    }
    .preferredColorScheme(.dark)
}
