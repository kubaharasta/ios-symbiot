//
//  HapticsManaging.swift
//  Symbiot
//
//  Created by Jakub Harašta on 25.01.2026.
//

import CoreHaptics

protocol HapticManaging {
    
    func play(_ pattern: CHHapticPattern)
    
    func playSelection()
    
    func playSuccess()
    
    func playWarning()
    
}
