//
//  NonARCreatureView.swift
//  Symbiot
//
//  Created by Jakub Harašta on 22.01.2026.
//

import SwiftUI
import RealityKit
import ARKit

struct NonARCreatureView: UIViewRepresentable {
    // Limity zoomu
    var minScale: Float = 1.0
    var maxScale: Float = 1.4
    var visualState: CreatureVisualState
    var symbiotColor: UIColor?
    
    var isSleeping: Bool = false

    var expression: CreatureEntity.Expression = .neutral
    
    var backgroundColor: UIColor = {
        if let cg = UIColor(named: "Background") {
            return cg
        } else {
            return UIColor.black
        }
    }()

    final class Coordinator {
        var creature: CreatureEntity?
        var rotationNode: Entity?

        // Stav rotace a zoomu
        var baseRotationY: Float = 0
        var currentRotationY: Float = 0

        var baseScale: Float = 1.0
        var currentScale: Float = 1.0

        // Počáteční hodnoty gest
        var panStartX: CGFloat?
        var pinchStartScale: CGFloat?
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> ARView {

        let view = NonARStaticARView(frame: .zero)
        view.nonARBackgroundColor = backgroundColor

        // Vypnout AR a kamera feed
        enforceNonARMode(on: view, backgroundColor: backgroundColor)

        // Kamera
        let camera = PerspectiveCamera()
        let cameraAnchor = AnchorEntity(world: [0, 0.1, 0.6])
        cameraAnchor.addChild(camera)
        view.scene.addAnchor(cameraAnchor)

        // Světlo
        view.environment.lighting.intensityExponent = 1.0
        view.environment.lighting.resource = nil

        let lightAnchor = AnchorEntity(world: .zero)
        let directional = DirectionalLight()
        directional.light.intensity = 15000
        directional.light.color = .white
        directional.orientation = simd_quatf(angle: -.pi/6, axis: [1,0,0])
        lightAnchor.addChild(directional)
        view.scene.addAnchor(lightAnchor)

        // Anchor + wrapper pro rotaci/zoom
        let creatureAnchor = AnchorEntity(world: .zero)
        view.scene.addAnchor(creatureAnchor)

        let rotationNode = Entity()
        rotationNode.position = .zero
        creatureAnchor.addChild(rotationNode)
        context.coordinator.rotationNode = rotationNode

        // Symbiot
        let creature = CreatureEntity()
        creature.position = [0, -0.03, 0]
        creature.scale = [1, 1, 1]
        rotationNode.addChild(creature)
        context.coordinator.creature = creature
        
        // Set color if provided
        if let color = symbiotColor {
            creature.setColor(color)
        }
        
        creature.playIdleAnimation()
        if isSleeping {
            creature.sleep()
        } else {
            creature.wakeUp()
        }
        
        if !isSleeping {
            creature.setExpression(expression)
        }

        // Gesta
        let pan = UIPanGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePan(_:)))
        pan.maximumNumberOfTouches = 1
        view.addGestureRecognizer(pan)

        let pinch = UIPinchGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handlePinch(_:)))
        view.addGestureRecognizer(pinch)

        let doubleTap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        view.addGestureRecognizer(doubleTap)

        // Limity zoomu do koordinatoru
        objc_setAssociatedObject(context.coordinator, &NonARCreatureViewKeys.scaleLimits, (minScale, maxScale), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        return view
    }

    func updateUIView(_ uiView: ARView, context: Context) {
        enforceNonARMode(on: uiView, backgroundColor: backgroundColor)

        guard let creature = context.coordinator.creature else { return }

        if let color = symbiotColor {
            creature.setColor(color)
        }

        switch visualState {

        case .sleeping:
            creature.sleep()
            creature.stopCrying()

        case .crying:
            creature.wakeUp()
            creature.startCrying()
            creature.setExpression(.sad)

        case .happy:
            creature.wakeUp()
            creature.stopCrying()
            creature.setExpression(.happy)

        case .neutral:
            creature.wakeUp()
            creature.stopCrying()
            creature.setExpression(.neutral)

        case .sad:
            creature.wakeUp()
            creature.stopCrying()
            creature.setExpression(.sad)
        }
    }




    // MARK: - Helpers

    private func enforceNonARMode(on view: ARView, backgroundColor: UIColor) {
        view.automaticallyConfigureSession = false
        view.session.pause()

        // Zajistit neprůhledné pozadí a vypnout kameru
        view.environment.background = .color(backgroundColor)
        view.backgroundColor = backgroundColor

        if let metalLayer = view.layer as? CAMetalLayer {
            metalLayer.isOpaque = true
            metalLayer.contents = nil
        }
    }
}

private enum NonARCreatureViewKeys {
    static var scaleLimits: UInt8 = 0
}

// MARK: - subclass ARView, která vynucuje non‑AR režim

private final class NonARStaticARView: ARView {
    var nonARBackgroundColor: UIColor = {
        if let cg = UIColor(named: "Background") {
            return cg
        } else {
            return UIColor.black
        }
    }()

    override func didMoveToWindow() {
        super.didMoveToWindow()
        enforceNonAR()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        enforceNonAR()
    }

    private func enforceNonAR() {
        automaticallyConfigureSession = false
        session.pause()

        environment.background = .color(nonARBackgroundColor)
        backgroundColor = nonARBackgroundColor

        if let metalLayer = layer as? CAMetalLayer {
            metalLayer.isOpaque = true
            metalLayer.contents = nil
        }
    }
}

// MARK: - interakce uživatele

private extension NonARCreatureView.Coordinator {

    @objc func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let rotationNode = rotationNode else { return }
        let translation = gesture.translation(in: gesture.view)

        switch gesture.state {
        case .began:
            panStartX = translation.x
            baseRotationY = currentRotationY

        case .changed:
            guard let startX = panStartX else { return }
            let dxTotal = translation.x - startX

            let width = max(gesture.view?.bounds.width ?? 300, 1)
            let deltaAngle = Float(dxTotal / width) * .pi
            currentRotationY = baseRotationY + deltaAngle

            var t = rotationNode.transform
            t.rotation = simd_quatf(angle: currentRotationY, axis: [0,1,0])
            rotationNode.move(to: t, relativeTo: rotationNode.parent, duration: 0)

        case .ended, .cancelled, .failed:
            baseRotationY = currentRotationY
            panStartX = nil

        default:
            break
        }
    }

    @objc func handlePinch(_ gesture: UIPinchGestureRecognizer) {
        guard let rotationNode = rotationNode else { return }
        let (minScale, maxScale) = (objc_getAssociatedObject(self, &NonARCreatureViewKeys.scaleLimits) as? (Float, Float)) ?? (0.5, 2.0)

        switch gesture.state {
        case .began:
            pinchStartScale = gesture.scale
            baseScale = currentScale

        case .changed:
            guard let startScale = pinchStartScale, startScale > 0 else { return }
            let ratio = Float(gesture.scale / startScale)
            currentScale = max(min(baseScale * ratio, maxScale), minScale)

            var t = rotationNode.transform
            t.scale = [currentScale, currentScale, currentScale]
            rotationNode.move(to: t, relativeTo: rotationNode.parent, duration: 0)

        case .ended, .cancelled, .failed:
            baseScale = currentScale
            pinchStartScale = nil

        default:
            break
        }
    }

    @objc func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
        guard let rotationNode = rotationNode else { return }

        currentRotationY = 0
        baseRotationY = 0
        currentScale = 1
        baseScale = 1

        var t = rotationNode.transform
        t.rotation = simd_quatf(angle: 0, axis: [0,1,0])
        t.scale = [1,1,1]
        rotationNode.move(to: t, relativeTo: rotationNode.parent, duration: 0)
    }
}
