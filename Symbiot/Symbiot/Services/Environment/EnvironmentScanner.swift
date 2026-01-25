//
//  EnvironmentScanner.swift
//  Symbiot
//
//  Created by Auto on 24.01.2026.
//

import Foundation
import Vision
import ARKit
import Combine

#if os(iOS)
@Observable
class EnvironmentScanner {
    static let shared = EnvironmentScanner()
    
    // DNA: 0.0 = City, 1.0 = Nature
    var natureScore: Double = 0.5 {
        didSet {
            saveDNA()
            natureScoreSubject.send(natureScore)
        }
    }
    
    // Combine publisher for observing nature score changes
    let natureScoreSubject = CurrentValueSubject<Double, Never>(0.5)
    
    private let natureKeywords = ["nature", "forest", "tree", "grass", "flower", "plant", "garden", "leaf", "wood", "park", "outdoor"]
    private let cityKeywords = ["city", "building", "street", "road", "concrete", "office", "room", "indoor", "wall", "ceiling", "furniture"]
    
    private let dnaKey = "symbiot_dna_nature_score"
    private let smoothingFactor: Double = 0.9 // 90% old, 10% new
    
    private init() {
        loadDNA()
    }
    
    func analyze(frame: ARFrame) {
        let buffer = frame.capturedImage
        
        let request = VNClassifyImageRequest { [weak self] request, error in
            guard let self = self else { return }
            
            if let error = error {
                print("Vision classification error: \(error.localizedDescription)")
                return
            }
            
            guard let results = request.results as? [VNClassificationObservation],
                  !results.isEmpty else {
                return
            }
            
            self.calculateScore(from: Array(results.prefix(5)))
        }
        
        do {
            let handler = VNImageRequestHandler(cvPixelBuffer: buffer, orientation: .up, options: [:])
            try handler.perform([request])
        } catch {
            print("Vision handler error: \(error.localizedDescription)")
        }
    }
    
    private func calculateScore(from observations: [VNClassificationObservation]) {
        var naturePoints = 0.0
        var cityPoints = 0.0
        
        for result in observations {
            let id = result.identifier.lowercased()
            let confidence = Double(result.confidence)
            
            if natureKeywords.contains(where: { id.contains($0) }) {
                naturePoints += confidence
            } else if cityKeywords.contains(where: { id.contains($0) }) {
                cityPoints += confidence
            }
        }
        
        // Determine target score
        var target: Double = natureScore // default to current
        if naturePoints > cityPoints {
            target = 1.0
        } else if cityPoints > naturePoints {
            target = 0.0
        }
        // If equal or no matches, keep current score
        
        // Smooth transition to prevent flickering
        let newScore = (natureScore * smoothingFactor) + (target * (1.0 - smoothingFactor))
        
        DispatchQueue.main.async {
            self.natureScore = newScore
        }
    }
    
    private func saveDNA() {
        UserDefaults.standard.set(natureScore, forKey: dnaKey)
    }
    
    private func loadDNA() {
        if let saved = UserDefaults.standard.object(forKey: dnaKey) as? Double {
            natureScore = saved
            natureScoreSubject.send(natureScore)
        }
    }
}
#endif
