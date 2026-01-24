//
//  ARViewModel.swift
//  Symbiot
//
//  Created by Michaela Farlíková on 15.01.2026.
//

import Foundation
import Combine
import RealityKit
import UIKit
import ARKit
import SwiftUI
final class ARViewModel: ObservableObject {
    
    @Published var creatureAnchor: AnchorEntity?

    var objectWillChange: ObservableObjectPublisher //Pokud mi někdo vysvětlí co tohle dělá, budu rád XD
    
    weak var arView: ARView?
    
    init() {
        self.objectWillChange = ObjectWillChangePublisher()
    }
    
    var creature: CreatureEntity? //tohle by mělo být spíš ve state, ale už jsem to měl takhle todo: předělat
    struct Apple {
        let anchor: AnchorEntity
        let position: SIMD3<Float>   // world space
    }
    
    private(set) var apples: [Apple] = []
    
    func spawnApples(count: Int = 6,
                     minRadius: Float = 0.25,
                     maxRadius: Float = 0.60) {
        
        guard let arView,
              let creatureAnchor
        else { return }
        
        let center = creatureAnchor.position(relativeTo: nil)
        
        for _ in 0..<count {
            let angle = Float.random(in: 0..<(2 * .pi))
            let dist  = Float.random(in: minRadius...maxRadius)
            let offset = SIMD3<Float>(cos(angle) * dist, 0, sin(angle) * dist)
            
            let worldPos = center + offset + SIMD3<Float>(0, 0.03, 0)
            
            let appleAnchor = AnchorEntity(world: worldPos)
            
            let material = SimpleMaterial(color: .red, roughness: 0.4, isMetallic: false)
            let apple = ModelEntity(mesh: .generateSphere(radius: 0.025),
                                    materials: [material])
            apple.name = "apple"
            
            appleAnchor.addChild(apple)
            arView.scene.addAnchor(appleAnchor)
            
            apples.append(Apple(anchor: appleAnchor, position: worldPos))
        }
    }
    
    func clearApples() {
        for a in apples { a.anchor.removeFromParent() }
        apples.removeAll()
    }
    
    var onApplePicked: (() -> Void)?
    
    // ✅ zavolej během chůze (nebo po tapu opakovaně)
    func checkApplePickup(threshold: Float = 0.06) {
        guard let creatureAnchor else { return }
        
        let creaturePos = creatureAnchor.position(relativeTo: nil)
        
        // projdeme odzadu (bezpečné mazání)
        for i in apples.indices.reversed() {
            let applePos = apples[i].position
            let d = simd_distance(creaturePos, applePos)
            
            if d < threshold {
                // odstranit ze scény i z pole
                apples[i].anchor.removeFromParent()
                apples.remove(at: i)
                
                // ✅ NOTIFIKACE O SEBRÁNÍ
                onApplePicked?()
                
            }
        }
    }
    
}



