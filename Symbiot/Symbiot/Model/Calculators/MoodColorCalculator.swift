//
//  MoodColorCalculator.swift
//  Symbiot
//
//  Created by Auto on 20.01.2026.
//

import Foundation
import UIKit

struct MoodColorCalculator {
    // Deep Melancholy Blue (0%) -> Fresh Teal (50%) -> Bright Yellow (100%)
    static func calculateColor(from happiness: Double) -> (red: Double, green: Double, blue: Double) {
        let clampedHappiness = min(100.0, max(0.0, happiness))
        let normalized = clampedHappiness / 100.0
        
        // Key color points
        let sadRed: Double = 0.1
        let sadGreen: Double = 0.2
        let sadBlue: Double = 0.4
        
        let neutralRed: Double = 0.2
        let neutralGreen: Double = 0.7
        let neutralBlue: Double = 0.7
        
        let happyRed: Double = 1.0
        let happyGreen: Double = 0.9
        let happyBlue: Double = 0.0
        
        let red: Double
        let green: Double
        let blue: Double
        
        if normalized <= 0.5 {
            // Interpolate from sad (0%) to neutral (50%)
            let t = normalized * 2.0 // Scale to 0.0-1.0 for first half
            red = sadRed + (neutralRed - sadRed) * t
            green = sadGreen + (neutralGreen - sadGreen) * t
            blue = sadBlue + (neutralBlue - sadBlue) * t
        } else {
            // Interpolate from neutral (50%) to happy (100%)
            let t = (normalized - 0.5) * 2.0 // Scale to 0.0-1.0 for second half
            red = neutralRed + (happyRed - neutralRed) * t
            green = neutralGreen + (happyGreen - neutralGreen) * t
            blue = neutralBlue + (happyBlue - neutralBlue) * t
        }
        
        return (
            red: min(1.0, max(0.0, red)),
            green: min(1.0, max(0.0, green)),
            blue: min(1.0, max(0.0, blue))
        )
    }
    
    static func uiColor(from happiness: Double) -> UIColor {
        let rgb = calculateColor(from: happiness)
        return UIColor(
            red: CGFloat(rgb.red),
            green: CGFloat(rgb.green),
            blue: CGFloat(rgb.blue),
            alpha: 1.0
        )
    }
}
