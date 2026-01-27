//
//  ARView.swift
//  testDeploy
//
//  Created by Michaela Farlíková on 14.01.2026.
//

import SwiftUI
import ARKit
import RealityKit
import Combine

struct ARViewContainer: UIViewRepresentable {

    @Environment(SymbiotViewModel.self) private var symbiotViewModel
    
    @ObservedObject var viewModel: ARViewModel
    @Injected private var dataManager: DataManaging
    
    func makeCoordinator() -> Coordinator {
            Coordinator(self)
        }

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        
        viewModel.arView = arView
        
        context.coordinator.arView = arView
        context.coordinator.setupResetObserver()

        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        arView.session.run(config)
        
        let anchor = AnchorEntity(world: .zero)
        arView.scene.addAnchor(anchor)

        let creature = CreatureEntity()
        creature.position = [0, 0.1, 0]
        anchor.addChild(creature)

        viewModel.creature = creature
        viewModel.creatureAnchor = anchor

        anchor.isEnabled = false
        context.coordinator.placeCreatureWhenPlaneFound()

        /*let anchor = AnchorEntity(world: .zero)

        let creature = CreatureEntity()
        creature.position = [0, 0.1, 0]   // lokální offset v rámci anchoru
        anchor.addChild(creature)
        arView.scene.addAnchor(anchor)

        viewModel.creature = creature
        viewModel.creatureAnchor = anchor*/
        
        
        let tap = UITapGestureRecognizer(target: context.coordinator,
                                                 action: #selector(Coordinator.handleTap(_:)))
                arView.addGestureRecognizer(tap)
                context.coordinator.arView = arView
    
        
        
        
        let pan = UIPanGestureRecognizer(target: context.coordinator,
                                         action: #selector(Coordinator.handlePan(_:)))
        pan.maximumNumberOfTouches = 1
        arView.addGestureRecognizer(pan)

        
        // Set symbiot color based on current scheme
        #if os(iOS)
        if let symbiot = dataManager.fetchSymbiot() {
        let color: UIColor
        if ColorSchemeManager.shared.currentScheme == .location {
            // Use stored appearance color when switching schemes
            // Live nature score is only used for real-time updates via the observer
            if let appearance = symbiot.appearance {
                color = UIColor(
                    red: CGFloat(appearance.primaryColorRed),
                    green: CGFloat(appearance.primaryColorGreen),
                    blue: CGFloat(appearance.primaryColorBlue),
                    alpha: 1.0
                )
            } else {
                // Fallback to live nature score if no stored color
                let natureScore = EnvironmentScanner.shared.natureScore
                let rgb = ColorSchemeManager.shared.calculateLocationColor(from: natureScore)
                color = UIColor(
                    red: CGFloat(rgb.red),
                    green: CGFloat(rgb.green),
                    blue: CGFloat(rgb.blue),
                    alpha: 1.0
                )
            }
        } else if let appearance = symbiot.appearance {
                color = UIColor(
                    red: CGFloat(appearance.primaryColorRed),
                    green: CGFloat(appearance.primaryColorGreen),
                    blue: CGFloat(appearance.primaryColorBlue),
                    alpha: 1.0
                )
            } else {
                color = UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1.0)
            }
            creature.setColor(color)
        }
        
        // Invalidate any existing timer first
        context.coordinator.scanTimer?.invalidate()
        
        // Start environment scanning only if location scheme is active
        if ColorSchemeManager.shared.currentScheme == .location {
            context.coordinator.scanTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak arView] _ in
                guard let arView = arView,
                      let frame = arView.session.currentFrame else { return }
                EnvironmentScanner.shared.analyze(frame: frame)
            }
        }
        
        // Observe nature score changes and update color when location scheme is active
        let dataManager = self.dataManager
        let viewModel = self.viewModel
        context.coordinator.environmentCancellable = EnvironmentScanner.shared.natureScoreSubject
            .sink { (score: Double) in
                guard ColorSchemeManager.shared.currentScheme == .location,
                      let symbiot = dataManager.fetchSymbiot() else { return }
                
                // Update color based on DNA (only when actively scanning in AR)
                ColorSchemeManager.shared.updateSymbiotColor(
                    symbiot: symbiot,
                    dataManager: dataManager,
                    animated: true,
                    useLiveNatureScore: true
                )
                
                // Update creature color immediately
                if let creature = viewModel.creature {
                    let rgb = ColorSchemeManager.shared.calculateLocationColor(from: score)
                    let color = UIColor(
                        red: CGFloat(rgb.red),
                        green: CGFloat(rgb.green),
                        blue: CGFloat(rgb.blue),
                        alpha: 1.0
                    )
                    creature.setColor(color)
                }
            }
        #else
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
        #endif
        
        creature.playIdleAnimation()
        

        return arView
    }

    func updateUIView(_ uiView: ARView, context: Context) {
        // Always update creature color based on current scheme
        // This ensures color updates when scheme changes
        guard let creature = viewModel.creature,
              let symbiot = dataManager.fetchSymbiot() else { return }
        
        #if os(iOS)
        // Manage timer based on current scheme
        if ColorSchemeManager.shared.currentScheme == .location {
            // Start timer if not already running
            if context.coordinator.scanTimer == nil {
                context.coordinator.scanTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak uiView] _ in
                    guard let arView = uiView,
                          let frame = arView.session.currentFrame else { return }
                    EnvironmentScanner.shared.analyze(frame: frame)
                }
            }
        } else {
            // Stop timer if location scheme is not active
            context.coordinator.scanTimer?.invalidate()
            context.coordinator.scanTimer = nil
        }
        
        let color: UIColor
        if ColorSchemeManager.shared.currentScheme == .location {
            // Use stored appearance color when switching schemes
            // Live nature score is only used for real-time updates via the observer
            if let appearance = symbiot.appearance {
                color = UIColor(
                    red: CGFloat(appearance.primaryColorRed),
                    green: CGFloat(appearance.primaryColorGreen),
                    blue: CGFloat(appearance.primaryColorBlue),
                    alpha: 1.0
                )
            } else {
                // Fallback to live nature score if no stored color
                let natureScore = EnvironmentScanner.shared.natureScore
                let rgb = ColorSchemeManager.shared.calculateLocationColor(from: natureScore)
                color = UIColor(
                    red: CGFloat(rgb.red),
                    green: CGFloat(rgb.green),
                    blue: CGFloat(rgb.blue),
                    alpha: 1.0
                )
            }
        } else if let appearance = symbiot.appearance {
            color = UIColor(
                red: CGFloat(appearance.primaryColorRed),
                green: CGFloat(appearance.primaryColorGreen),
                blue: CGFloat(appearance.primaryColorBlue),
                alpha: 1.0
            )
        } else {
            color = UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1.0)
        }
        creature.setColor(color)
        #else
        if let appearance = symbiot.appearance {
            let color = UIColor(
                red: CGFloat(appearance.primaryColorRed),
                green: CGFloat(appearance.primaryColorGreen),
                blue: CGFloat(appearance.primaryColorBlue),
                alpha: 1.0
            )
            creature.setColor(color)
        }
        #endif
    }
    final class Coordinator: NSObject {
        var parent: ARViewContainer
        weak var arView: ARView?
        
        private var pickupTimer: Timer?
        #if os(iOS)
        var scanTimer: Timer?
        var environmentCancellable: AnyCancellable?
        #endif
        
        private var lastSpawnTime: CFTimeInterval = 0

        init(_ parent: ARViewContainer) {
            self.parent = parent
        }
        
        deinit {
            pickupTimer?.invalidate()
            fetchSub?.cancel()
            #if os(iOS)
            scanTimer?.invalidate()
            environmentCancellable?.cancel()
            #endif
        }
        var placementTimer: Timer?

        func placeCreatureWhenPlaneFound() {
            placementTimer?.invalidate()
            placementTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
                guard let self, let arView = self.arView else { return }

                // střed obrazovky
                let center = CGPoint(x: arView.bounds.midX, y: arView.bounds.midY)

                let results = arView.raycast(from: center, allowing: .existingPlaneGeometry, alignment: .horizontal)
                guard let first = results.first else { return }

                let t = first.worldTransform
                let pos = SIMD3<Float>(t.columns.3.x, t.columns.3.y, t.columns.3.z)

                // posuň kotvu na nalezený plane
                if let anchor = self.parent.viewModel.creatureAnchor {
                    var tr = anchor.transform
                    tr.translation = pos
                    anchor.transform = tr
                    anchor.isEnabled = true
                }

                // hotovo
                self.placementTimer?.invalidate()
                self.placementTimer = nil
            }
        }

        
        func setupResetObserver() {
            NotificationCenter.default.removeObserver(self, name: NSNotification.Name("ResetARSession"), object: nil)
            
            NotificationCenter.default.addObserver(
                forName: NSNotification.Name("ResetARSession"),
                object: nil,
                queue: .main
            ) { [weak self] _ in
                guard let self = self, let arView = self.arView else { return }
                                
                // 1. Reset Session a scény
                let config = ARWorldTrackingConfiguration()
                config.planeDetection = [.horizontal]
                arView.session.run(config, options: [.resetTracking, .removeExistingAnchors])
                arView.scene.anchors.removeAll()
                
                // 2. Re-inicializace symbiota
                let anchor = AnchorEntity(world: .zero)
                let creature = CreatureEntity()
                
                // Načtení a aplikace stávající barvy
                if let symbiot = self.parent.dataManager.fetchSymbiot(),
                   let appearance = symbiot.appearance {
                    let color = UIColor(
                        red: CGFloat(appearance.primaryColorRed),
                        green: CGFloat(appearance.primaryColorGreen),
                        blue: CGFloat(appearance.primaryColorBlue),
                        alpha: 1.0
                    )
                    creature.setColor(color)
                }
                
                creature.position = [0, 0.1, 0]
                anchor.addChild(creature)
                arView.scene.addAnchor(anchor)
                
                // 3. Update ViewModelu
                self.parent.viewModel.creature = creature
                self.parent.viewModel.creatureAnchor = anchor
                
                creature.playIdleAnimation()
            }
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

            switch parent.viewModel.mode {
                case .walkToTap:
                    moveCreatureSmoothly(toWorldPosition: targetWorldPos)

                case .fetch:
                    parent.viewModel.spawnBall(at: targetWorldPos)
                    startFetchFlow()
                }
        }
        private var fetchSub: Cancellable?

        private func startFetchUpdatesIfNeeded() {
            guard fetchSub == nil, let arView = arView else { return }
            fetchSub = arView.scene.subscribe(to: SceneEvents.Update.self) { [weak self] _ in
                self?.updateFetch()
            }
        }
        private func startFetchFlow() {
            startFetchUpdatesIfNeeded()

            guard let ball = parent.viewModel.currentBall else { return }
            parent.viewModel.beginFetchRunToBall()

            moveCreatureSmoothly(toWorldPosition: ball.worldPos)
        }
        
        private func updateFetch() {
            guard let arView = arView,
                  let creatureAnchor = parent.viewModel.creatureAnchor
            else {
                // Clean up if AR view is gone
                fetchSub?.cancel()
                fetchSub = nil
                return
            }

            let creaturePos = creatureAnchor.position(relativeTo: nil)

            let state = parent.viewModel.getFetchState()

            if state == "runningToBall" {
                guard let ball = parent.viewModel.currentBall else {
                    parent.viewModel.endFetch()
                    fetchSub?.cancel()
                    fetchSub = nil
                    return
                }

                let d = simd_distance(creaturePos, ball.worldPos)
                if d < 0.10 {
                    // sebrat míček
                    pickupBall(ball)
                    parent.viewModel.beginFetchReturnToUser()

                    // běž zpět k uživateli (kameře)
                    if let frame = arView.session.currentFrame {
                        let camT = frame.camera.transform
                        let userPos = SIMD3<Float>(camT.columns.3.x, camT.columns.3.y, camT.columns.3.z)

                        // cíl: kousek před kameru (aby to nebylo “v hlavě”)
                        var target = userPos
                        target.y = creaturePos.y
                        target += SIMD3<Float>(0, 0, -0.4) // cca 40 cm před uživatele ve world space (MVP)

                        moveCreatureSmoothly(toWorldPosition: target)
                    }
                }
            }
            else if state == "returningToUser" {
                guard let frame = arView.session.currentFrame else { return }
                let camT = frame.camera.transform
                let userPos = SIMD3<Float>(camT.columns.3.x, camT.columns.3.y, camT.columns.3.z)

                // dohnáno “k uživateli”
                let d = simd_distance(creaturePos, userPos)
                if d < 0.9 {
                    dropBallNearCreature()
                    parent.viewModel.onFetchCompleted?()
                    parent.viewModel.endFetch()
                    fetchSub?.cancel()
                    fetchSub = nil
                }
            }
        }
        private func pickupBall(_ ball: ARViewModel.Ball) {
            ball.anchor.removeFromParent()

            guard let creature = parent.viewModel.creature else { return }

            ball.model.removeFromParent()
            ball.model.position = [0.06, 0.10, 0.06]
            creature.addChild(ball.model)
            
            parent.symbiotViewModel.hapticsSelection()

            // jediný správný zápis stavu
            parent.viewModel.pickUpBall(ball.model)
        }
        private func dropBallNearCreature() {
            guard let arView = arView,
                  let creatureAnchor = parent.viewModel.creatureAnchor,
                  let ball = parent.viewModel.dropCarriedBall()
            else { return }

            let creaturePos = creatureAnchor.position(relativeTo: nil)
            let dropPos = creaturePos + SIMD3<Float>(0.1, 0.03, 0.1)

            let dropAnchor = AnchorEntity(world: dropPos)
            dropAnchor.addChild(ball)
            arView.scene.addAnchor(dropAnchor)

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                dropAnchor.removeFromParent()
            }
        }





        
        @objc func handlePan(_ sender: UIPanGestureRecognizer) {
            guard arView != nil else { return }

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




