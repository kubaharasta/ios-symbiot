//
//  ARView.swift
//  testDeploy
//
//  Created by Michaela Farlíková on 14.01.2026.
//

import SwiftUI
import ARKit
import RealityKit

struct ARViewContainer: UIViewRepresentable {

    @ObservedObject var viewModel: ARViewModel
    @Injected private var dataManager: DataManaging
    
    func makeCoordinator() -> Coordinator {
            Coordinator(self)
        }

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        
        viewModel.arView = arView

        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        arView.session.run(config)

        let anchor = AnchorEntity(world: .zero)

        let creature = CreatureEntity()
        creature.position = [0, 0.1, 0]   // lokální offset v rámci anchoru
        anchor.addChild(creature)
        arView.scene.addAnchor(anchor)

        viewModel.creature = creature
        viewModel.creatureAnchor = anchor
        
        let tap = UITapGestureRecognizer(target: context.coordinator,
                                                 action: #selector(Coordinator.handleTap(_:)))
                arView.addGestureRecognizer(tap)
                context.coordinator.arView = arView
        
        let pan = UIPanGestureRecognizer(target: context.coordinator,
                                         action: #selector(Coordinator.handlePan(_:)))
        pan.maximumNumberOfTouches = 1
        arView.addGestureRecognizer(pan)

        
        // Set symbiot color if available
        if let symbiot = dataManager.fetchSymbiot(),
           let appearance = symbiot.appearance {
            let color = UIColor(
                red: CGFloat(appearance.primaryColorRed),
                green: CGFloat(appearance.primaryColorGreen),
                blue: CGFloat(appearance.primaryColorBlue),
                alpha: 1.0
            )
            creature.setColor(color)
        }
        
        creature.playIdleAnimation()
        

        return arView
    }

    func updateUIView(_ uiView: ARView, context: Context) {
        // Update creature color if symbiot color changed
        if let symbiot = dataManager.fetchSymbiot(),
           let appearance = symbiot.appearance,
           let creature = viewModel.creature {
            let color = UIColor(
                red: CGFloat(appearance.primaryColorRed),
                green: CGFloat(appearance.primaryColorGreen),
                blue: CGFloat(appearance.primaryColorBlue),
                alpha: 1.0
            )
            creature.setColor(color)
        }
    }
    final class Coordinator: NSObject {
        var parent: ARViewContainer
        weak var arView: ARView?
        
        private var pickupTimer: Timer?
        
        private var lastSpawnTime: CFTimeInterval = 0

        init(_ parent: ARViewContainer) {
            self.parent = parent
        }
        
        private func startPickupChecks(duration: TimeInterval) {
            pickupTimer?.invalidate()

            pickupTimer = Timer.scheduledTimer(withTimeInterval: 1.0/30.0, repeats: true) { [weak self] _ in
                self?.parent.viewModel.checkApplePickup(threshold: 0.06)
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + duration) { [weak self] in
                self?.pickupTimer?.invalidate()
                self?.pickupTimer = nil
            }
        }

        @objc func handleTap(_ sender: UITapGestureRecognizer) {
            guard let arView = arView else { return }
            let location = sender.location(in: arView)

            // Raycast na existující plochy (z detekce)
            let results = arView.raycast(from: location,
                                         allowing: .existingPlaneGeometry,
                                         alignment: .horizontal)

            guard let first = results.first else { return }

            // Z worldTransform si vezmeme pozici
            let worldTransform = first.worldTransform
            let pos = SIMD3<Float>(worldTransform.columns.3.x,
                                   worldTransform.columns.3.y,
                                   worldTransform.columns.3.z)

            // Malý offset nahoru, ať není v podlaze
            let targetWorldPos = pos + SIMD3<Float>(0, 0.0, 0)

            moveCreatureSmoothly(toWorldPosition: targetWorldPos)
        }
        
        @objc func handlePan(_ sender: UIPanGestureRecognizer) {
            guard let arView else { return }

            // throttling: ne každou mikro-změnu, ať to nelaguje
            let now = CACurrentMediaTime()
            let dt = now - lastSpawnTime
            
            


            switch sender.state {
            case .began, .changed:
                // 30 Hz cca
                if dt > (1.0 / 30.0) {
                    lastSpawnTime = now

                    // teď neřešíme "jestli uživatel swipuje po tvorovi"
                    // jen spawn vody při swipe
                    parent.viewModel.registerWashStroke()
                    parent.viewModel.spawnWaterBurst(intensity: 4)
                }

            default:
                break
            }
        }

        private func moveCreatureSmoothly(toWorldPosition worldPos: SIMD3<Float>) {
            guard
                let creature = parent.viewModel.creature,
                let anchor = parent.viewModel.creatureAnchor
            else { return }

            // aktuální pozice anchoru ve world space
            let current = anchor.position(relativeTo: nil)

            // směr k cíli (ignoruj výšku -> otáčíme jen kolem Y)
            var dir = worldPos - current
            dir.y = 0

            // když je cíl moc blízko, neotáčej (aby to necukalo)
            let lenSq = simd_length_squared(dir)
            if lenSq < 0.000001 {
                // jen přesun bez rotace
                var t = anchor.transform
                t.translation = worldPos

                creature.pauseIdleAnimation()
                anchor.move(to: t, relativeTo: nil, duration: 0.35, timingFunction: .easeInOut)
                startPickupChecks(duration: 0.40)

                DispatchQueue.main.asyncAfter(deadline: .now() + 0.36) { creature.resumeIdleAnimation() }
                return
            }

            dir = simd_normalize(dir)

            // yaw: otočení kolem Y tak, aby +Z mířilo do směru dir
            let yaw = atan2(dir.x, dir.z)
            let rot = simd_quatf(angle: yaw, axis: [0, 1, 0])

            var targetT = anchor.transform
            targetT.translation = worldPos
            targetT.rotation = rot

            creature.pauseIdleAnimation()
            creature.startWalk(stepRate: 3.0, stride: 0.018)

            anchor.move(to: targetT, relativeTo: nil, duration: 0.80, timingFunction: .easeInOut)
            startPickupChecks(duration: 0.85)


            DispatchQueue.main.asyncAfter(deadline: .now() + 0.36) {
                creature.stopWalk()
                creature.resumeIdleAnimation()
            }

        }
    }
}




