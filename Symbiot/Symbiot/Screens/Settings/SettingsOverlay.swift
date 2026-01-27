//
//  SettingsOverlay.swift
//  Symbiot
//
//  Created by Jakub Harašta on 20.01.2026.
//

import SwiftUI

struct SettingsOverlay<Content: View>: View {
    @Binding var isPresented: Bool
    let title: LocalizedStringResource?
    @ViewBuilder let content: Content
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
    
    var body: some View {
        ZStack {
            if isPresented {
                Color.black.opacity(0.6)
                    .ignoresSafeArea()
                    .onTapGesture { isPresented = false }
                
                VStack(spacing: 0) {
                    HStack {
                        Text(String(localized: title ?? "Settings").uppercased())
                            .font(.headline.bold())
                            .tracking(1)
                            .foregroundColor(primaryColor)
                        Spacer()
                        Button { isPresented = false } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(Colors.Contrast.gray500)
                        }
                    }
                    .padding(.bottom, 20)
                    
                    content
                }
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(primaryColor.opacity(0.3), lineWidth: 1)
                        )
                )
                .padding(.horizontal, 40)
                .transition(.scale(scale: 0.9).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: isPresented)
    }
}
