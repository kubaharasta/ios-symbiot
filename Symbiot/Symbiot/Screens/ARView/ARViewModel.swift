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
    var onFetchCompleted: (() -> Void)?
    
    

    enum InteractionMode {
        case walkToTap
        case fetch
    }

    @Published var mode: InteractionMode = .walkToTap
    
    struct Ball {
            let anchor: AnchorEntity
            let model: ModelEntity
            let worldPos: SIMD3<Float>
        }

    private(set) var currentBall: Ball?
    private(set) var carriedBall: ModelEntity?
    
    // fetch flow
   private var fetchState: FetchState = .idle
   private enum FetchState { case idle, runningToBall, returningToUser }



    
   func spawnBall(at worldPos: SIMD3<Float>) {
       guard let arView else { return }

       // když už míček existuje, smaž ho (MVP)
       clearBall()

       let anchor = AnchorEntity(world: worldPos)

       let mat = SimpleMaterial(color: .white, roughness: 0.2, isMetallic: false)
       let ball = ModelEntity(mesh: .generateSphere(radius: 0.025), materials: [mat])
       ball.name = "fetch_ball"

       anchor.addChild(ball)
       arView.scene.addAnchor(anchor)

       currentBall = Ball(anchor: anchor, model: ball, worldPos: worldPos)
   }

   func clearBall() {
       currentBall?.anchor.removeFromParent()
       currentBall = nil

       carriedBall?.removeFromParent()
       carriedBall = nil

       fetchState = .idle
   }
    
    @Published var creatureAnchor: AnchorEntity?

    var objectWillChange: ObservableObjectPublisher //Pokud mi někdo vysvětlí co tohle dělá, budu rád XD
    
    weak var arView: ARView?
    
    var onWashStroke: (() -> Void)?
    //var onWashCompleted: (() -> Void)?
    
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

            
            let appleMaterial = SimpleMaterial(
                color: UIColor(red: 0.85, green: 0.1, blue: 0.1, alpha: 1.0),
                roughness: 0.35,
                isMetallic: false
            )

            let appleBody = ModelEntity(
                mesh: .generateSphere(radius: 0.025),
                materials: [appleMaterial]
            )
            appleBody.scale = [1.0, 0.95, 1.0] // lehce “zploštělé”
            appleBody.name = "apple_body"

            
            let stemMaterial = SimpleMaterial(
                color: UIColor(red: 0.15, green: 0.35, blue: 0.18, alpha: 1.0),
                roughness: 0.6,
                isMetallic: false
            )

            let stemLeft = ModelEntity(
                mesh: .generateCylinder(height: 0.018, radius: 0.002),
                materials: [stemMaterial]
            )

            let stemRight = ModelEntity(
                mesh: .generateCylinder(height: 0.018, radius: 0.002),
                materials: [stemMaterial]
            )

            // umístění stopky NAHOŘE
            stemLeft.position = [0, 0.026, 0]
            stemRight.position = [0, 0.026, 0]

            // natočení do tvaru V
            stemLeft.transform.rotation =
                simd_quatf(angle: .pi / 6, axis: [0, 0, 1])
            stemRight.transform.rotation =
                simd_quatf(angle: -.pi / 6, axis: [0, 0, 1])

            // složení jablka
            appleBody.addChild(stemLeft)
            appleBody.addChild(stemRight)

            appleAnchor.addChild(appleBody)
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
    
    func spawnWaterBurst(intensity: Int = 6) {
         guard let arView,
               let anchor = creatureAnchor
         else { return }

         // spawn u tvora (world space)
         let base = anchor.position(relativeTo: nil) + SIMD3<Float>(0, 0.10, 0) // cca “tělo/hlava”

         for _ in 0..<intensity {
             let drop = ModelEntity(
                 mesh: .generateSphere(radius: 0.006),
                 materials: [SimpleMaterial(color: .systemBlue, roughness: 0.2, isMetallic: false)]
             )

             // trochu rozptyl kolem
             drop.position = [
                 Float.random(in: -0.03...0.03),
                 Float.random(in: -0.02...0.04),
                 Float.random(in: -0.03...0.03)
             ]

             let dropAnchor = AnchorEntity(world: base)
             dropAnchor.addChild(drop)
             arView.scene.addAnchor(dropAnchor)

             // krátký “výstřik” + zmizení
             var t = drop.transform
             t.translation += SIMD3<Float>(
                 Float.random(in: -0.02...0.02),
                 Float.random(in: 0.06...0.12),
                 Float.random(in: -0.02...0.02)
             )
             drop.move(to: t, relativeTo: drop.parent, duration: 0.25, timingFunction: .easeOut)

             // fade out (jednoduše zmenšením)
             DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                 var t2 = drop.transform
                 t2.scale = SIMD3<Float>(repeating: 0.01)
                 drop.move(to: t2, relativeTo: drop.parent, duration: 0.18, timingFunction: .easeIn)
             }

             // cleanup
             DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                 dropAnchor.removeFromParent()
             }
         }
     }
    func beginFetchRunToBall() { fetchState = .runningToBall }
    func beginFetchReturnToUser() { fetchState = .returningToUser }
    func endFetch() { fetchState = .idle }
    func getFetchState() -> String {
        switch fetchState { case .idle: return "idle"
        case .runningToBall: return "runningToBall"
        case .returningToUser: return "returningToUser" }
    }
    func pickUpBall(_ model: ModelEntity) {
        carriedBall = model
        currentBall = nil
    }

    func dropCarriedBall() -> ModelEntity? {
        let ball = carriedBall
        carriedBall = nil
        return ball
    }

    func clearBallState() {
        currentBall?.anchor.removeFromParent()
        currentBall = nil
        carriedBall = nil
        fetchState = .idle
    }


 }
    
extension ARViewModel {
    func registerWashStroke() {
        onWashStroke?()
    }
}




