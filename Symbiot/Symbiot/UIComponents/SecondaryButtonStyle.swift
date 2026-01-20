//
//  Untitled.swift
//  Symbiot
//
//  Created by Jakub Harašta on 20.01.2026.
//

import SwiftUI

struct SecondaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled
    var color: Color = Colors.primary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .frame(maxWidth: .infinity)
            .foregroundStyle(isEnabled ? color : Colors.Contrast.gray800)
            .padding()
            .background(
                ZStack {
                    Capsule()
                        .fill(.ultraThinMaterial)
                    
                    Capsule()
                        .stroke(
                            LinearGradient(
                                colors: [color.opacity(0.4), .clear, color.opacity(0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2.5
                        )
                }
            )
            .shadow(color: color.opacity(isEnabled ? 0.3 : 0), radius: configuration.isPressed ? 15 : 5)
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(isEnabled ? 1 : 0.5)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == SecondaryButtonStyle {
    static var secondarySymbiot: SecondaryButtonStyle { SecondaryButtonStyle() }
    
    static func secondarySymbiot(color: Color) -> SecondaryButtonStyle {
        SecondaryButtonStyle(color: color)
    }
}

#Preview {
    ZStack {
        Colors.background.ignoresSafeArea()
        
        Circle()
            .fill(Colors.secondary.opacity(0.5))
            .frame(width: 400)
            .blur(radius: 60)
            .offset(x: 100, y: 0)

        VStack(spacing: 25) {

            Button("Action") {
                print("Secondary tapped")
            }
            .buttonStyle(.secondarySymbiot(color: Colors.Mood.happy))
            
            Button("Delete") {
                print("Delete tapped")
            }
            .buttonStyle(.secondarySymbiot(color: Colors.Functional.delete))
            
            Button("Disabled") {
                
            }
            .buttonStyle(.secondarySymbiot)
            .disabled(true)
        }
        .padding(30)
    }
}
