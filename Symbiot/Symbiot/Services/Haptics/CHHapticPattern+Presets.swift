//
//  CHHapticPattern+Presets.swift
//  Symbiot
//
//  Created by Jakub Harašta on 25.01.2026.
//

import CoreHaptics

extension CHHapticPattern {
    static var selection: CHHapticPattern? {
        let event = CHHapticEvent(eventType: .hapticTransient, parameters: [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.5),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.3)
        ], relativeTime: 0)
        return try? CHHapticPattern(events: [event], parameters: [])
    }

    static var success: CHHapticPattern? {
        let transient = CHHapticEvent(eventType: .hapticTransient, parameters: [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: 1.0)
        ], relativeTime: 0)

        let continuous = CHHapticEvent(eventType: .hapticContinuous, parameters: [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)
        ], relativeTime: 0.1, duration: 0.2) // 0.2s dlouhé zahučení po úvodním kliku

        return try? CHHapticPattern(events: [transient, continuous], parameters: [])
    }
    
    static var warning: CHHapticPattern? {
        var events = [CHHapticEvent]()
        
        for i in 0..<3 {
            let relativeTime = Double(i) * 0.1
            let event = CHHapticEvent(
                eventType: .hapticTransient,
                parameters: [
                    CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
                    CHHapticEventParameter(parameterID: .hapticSharpness, value: 1.0)
                ],
                relativeTime: relativeTime
            )
            events.append(event)
        }
        
        return try? CHHapticPattern(events: events, parameters: [])
    }
}
