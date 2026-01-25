//
//  HapticsManager.swift
//  Symbiot
//
//  Created by Jakub Harašta on 25.01.2026.
//

import CoreHaptics
import UIKit

final class HapticManager: HapticManaging {
    private var engine: CHHapticEngine?

    init() {
        prepareEngine()
    }

    private func prepareEngine() {
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else { return }
        do {
            engine = try CHHapticEngine()
            try engine?.start()
            
            engine?.stoppedHandler = { reason in
                print("Haptic Engine Stopped: \(reason)")
            }
            engine?.resetHandler = { [weak self] in
                try? self?.engine?.start()
            }
        } catch {
            print("Haptic Engine Error: \(error.localizedDescription)")
        }
    }

    func play(_ pattern: CHHapticPattern) {
        let isHapticsEnabled = UserDefaults.standard.bool(forKey: "hapticsEnabled")
        
        guard isHapticsEnabled, CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
            return
        }
        
        do {
            try engine?.start()
            let player = try engine?.makePlayer(with: pattern)
            try player?.start(atTime: 0)
        } catch {
            print("Failed to play haptic pattern: \(error.localizedDescription)")
        }
    }

    func playSelection() {
        if let pattern = CHHapticPattern.selection {
            play(pattern)
        }
    }

    func playSuccess() {
        if let pattern = CHHapticPattern.success {
            play(pattern)
        }
    }
    
    func playWarning() {
        if let pattern = CHHapticPattern.warning {
            play(pattern)
        }
    }
}
