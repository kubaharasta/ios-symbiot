//
//  MoodColorCalculator.swift
//  Symbiot
//
//  Created by Auto on 20.01.2026.
//

import Foundation
import UIKit

struct MoodColorCalculator {
    // Blue (0%) to yellow (100%)
    static func calculateColor(from happiness: Double) -> (red: Double, green: Double, blue: Double) {
        let clampedHappiness = min(100.0, max(0.0, happiness))
        let normalized = clampedHappiness / 100.0
        
        let blueRed: Double = 0.0
        let blueGreen: Double = 0.4
        let blueBlue: Double = 1.0
        
        let yellowRed: Double = 1.0
        let yellowGreen: Double = 0.9
        let yellowBlue: Double = 0.0
        
        let red = blueRed + (yellowRed - blueRed) * normalized
        let green = blueGreen + (yellowGreen - blueGreen) * normalized
        let blue = blueBlue + (yellowBlue - blueBlue) * normalized
        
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
