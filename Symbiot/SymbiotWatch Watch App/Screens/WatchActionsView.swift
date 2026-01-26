//
//  WatchActionsView.swift
//  Symbiot
//
//  Created by Jakub Harašta on 22.01.2026.
//

import SwiftUI
import WatchConnectivity

struct WatchActionsView: View {
    // Resolve the phone connector explicitly instead of using @Injected
    private let phoneConnector: PhoneConnecting
    
    init(phoneConnector: PhoneConnecting = DIContainer.shared.resolve()) {
        self.phoneConnector = phoneConnector
    }
    
    var body: some View {
        ZStack {
            Colors.background.ignoresSafeArea()
            VStack(spacing: 10) {
                HStack {
                    Text("Actions")
                        .font(.caption2.bold())
                        .foregroundColor(Colors.Contrast.gray200)
                    Spacer()
                }
                
                HStack(spacing: 30) {
                    Button {
                        sendAction("feed")
                    } label: {
                        actionCircle(icon: "fork.knife", label: "Feed", color: Colors.Stats.hunger)
                    }
                    .buttonStyle(.plain)
                    
                    Button {
                        sendAction("play")
                    } label: {
                        actionCircle(icon: "figure.australian.football", label: "Play", color: Colors.Stats.energy)
                    }
                    .buttonStyle(.plain)
                }
                HStack(spacing: 30) {
                    Button {
                        sendAction("pet")
                    } label: {
                        actionCircle(icon: "hand.raised.fill", label: "Pet", color: Colors.Stats.happiness)
                    }
                    .buttonStyle(.plain)
                    
                    Button {
                        sendAction("wash")
                    } label: {
                        actionCircle(icon: "drop.fill", label: "Wash", color: Colors.Stats.cleanliness)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
    
    func actionCircle(icon: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            ZStack {
                Circle().fill(color.opacity(0.2))
                Circle().stroke(color, lineWidth: 1.5)
                Image(systemName: icon).foregroundColor(color)
                    .font(.system(size: 24))
                    .frame(width: 30)
            }
            .frame(width: 65, height: 65)
            
            Text(label).font(.system(size: 10)).foregroundColor(Colors.Contrast.gray200)
        }
    }
    
    private func sendAction(_ action: String) {
        phoneConnector.sendAction(action)
    }
}

#Preview {
    WatchActionsView()
}
