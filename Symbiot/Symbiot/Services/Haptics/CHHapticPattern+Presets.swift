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
        let event1 = CHHapticEvent(eventType: .hapticTransient, parameters: [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.8),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)
        ], relativeTime: 0)
        let event2 = CHHapticEvent(eventType: .hapticTransient, parameters: [
            CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0),
            CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.8)
        ], relativeTime: 0.1)
        return try? CHHapticPattern(events: [event1, event2], parameters: [])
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
