//
//  PrimaryButtonStyle.swift
//  Symbiot
//
//  Created by Jakub Harašta on 20.01.2026.
//

import SwiftUI

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) var isEnabled
    var color: Color = Colors.primary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline.bold())
            .frame(maxWidth: .infinity)
            .foregroundStyle(.black)
            .padding()
            .background(
                Capsule()
                    .fill(color)
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.6), lineWidth: 1.5)
                            .blur(radius: 0.5)
                            .offset(y: 1)
                            .mask(Capsule().fill(LinearGradient(colors: [.white, .clear], startPoint: .top, endPoint: .center)))
                
                    )
                    .shadow(color: color.opacity(isEnabled ? 0.8 : 0), radius: configuration.isPressed ? 20 : 10)
            )
            
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .opacity(isEnabled ? 1 : 0.4)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
    
    static func primary(color: Color) -> PrimaryButtonStyle {
        PrimaryButtonStyle(color: color)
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
        
        VStack(spacing: 20) {
            Button("Play") {
                print("Play tapped")
            }
            .buttonStyle(.primary)
            
            Button("Feed") {
                print("Feed tapped")
            }
            .buttonStyle(.primary(color: Colors.Stats.hunger))
            
            Button("Disabled") {
                
            }
            .buttonStyle(.primary)
            .disabled(true)
        }
        .padding()
    }
}
