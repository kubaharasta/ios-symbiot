//
//  CreatureEntity.swift
//  Symbiot
//
//  Created by Michaela Farlíková on 15.01.2026.
//



import Foundation
import RealityKit
import UIKit
import Combine


final class CreatureEntity: Entity {

    private var leftEyeEntity: ModelEntity?
    private var rightEyeEntity: ModelEntity?
    private var mouthEntity: ModelEntity?
    
    enum Expression {
        case happy   // U
        case neutral // —
        case sad     // ∩
    }

    private(set) var currentExpression: Expression = .neutral

    private var mouthLeftCorner: ModelEntity?
    private var mouthRightCorner: ModelEntity?
    private var mouthBaseTransform: Transform = .identity


    private var awakeEyeMaterial = SimpleMaterial(color: .black, roughness: 0.2, isMetallic: false)
    private var sleepEyeMaterial = SimpleMaterial(color: .white, roughness: 0.25, isMetallic: false)

     var isSleeping: Bool = false

    private var zzzRoot: Entity?
    private var zzzSubscription: Cancellable?
    private var zzzTime: Float = 0


    private let body: ModelEntity
    private let head: ModelEntity
    private let leftArm: ModelEntity
    private let rightArm: ModelEntity
    private let leftLeg: ModelEntity
    private let rightLeg: ModelEntity

    private var material: SimpleMaterial
    private var currentTint: UIColor = UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1.0) // Default to neutral gray
    
    private var effectRoot: Entity?
    private var effectSubscription: Cancellable?
    private var particleParams: [ParticleParam] = []
    private var effectTime: Float = 0
    
    private var idleSubscription: Cancellable?
    private var idleTime: Float = 0

    private var bodyBaseTransform: Transform = .identity
    private var headBaseTransform: Transform = .identity
    private var leftArmBaseTransform: Transform = .identity
    private var rightArmBaseTransform: Transform = .identity

    private var waveSubscription: Cancellable?
    private var waveTime: Float = 0
    private var rightArmWaveBase: Transform = .identity
    
    private var isWavingRight = false
    
    private var initialTransform: Transform?

    private var idlePaused: Bool = false  // NEW: flag pro pauzu idle

    private var walkSubscription: Cancellable?
    private var walkTime: Float = 0
    private var isWalking: Bool = false

    private var leftLegBaseTransform: Transform = .identity
    private var rightLegBaseTransform: Transform = .identity
    
    // crying system
    private var cryRoot: Entity?
    private var crySubscription: Cancellable?
    private var cryTime: Float = 0
    private var isCrying: Bool = false



    required init() {
        self.material = SimpleMaterial(color: .white, roughness: 0.15, isMetallic: false)
        let defaultColor = UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 0.98)
        self.material.color = .init(tint: defaultColor, texture: nil)
        self.currentTint = defaultColor


        
        // MENŠÍ TĚLO + lehký elipsoid (scale)
        body = ModelEntity(
            mesh: .generateSphere(radius: 0.055),
            materials: [material]
        )
        body.scale = [1.0, 1.18, 0.95]
        
        let bodyGlow = PointLight()
        bodyGlow.name = "body_glow"
        bodyGlow.position = body.position
        bodyGlow.light.intensity = 2500          // brighter = more glow
        bodyGlow.light.attenuationRadius = 0.20  // how far light reaches
        bodyGlow.light.color = .white
        
        body.addChild(bodyGlow)

        // VĚTŠÍ HLAVA + lehké zploštění
        head = ModelEntity(
            mesh: .generateSphere(radius: 0.075),
            materials: [material]
        )
        head.scale = [1.15, 0.83, 0.95]

        // KRATŠÍ, baculatější končetiny
        leftArm  = makeCapsule(radius: 0.014, height: 0.030, material: material)
        rightArm = makeCapsule(radius: 0.014, height: 0.030, material: material)

        leftLeg  = makeCapsule(radius: 0.016, height: 0.040, material: material)
        rightLeg = makeCapsule(radius: 0.016, height: 0.040, material: material)

        // (VOLITELNÉ, ale hodně pomáhá siluetě) malá "chodidla"
        let leftFoot = ModelEntity(mesh: .generateSphere(radius: 0.020), materials: [material])
        let rightFoot = ModelEntity(mesh: .generateSphere(radius: 0.020), materials: [material])
        leftFoot.position = [0, -0.020, 0.010]
        rightFoot.position = [0, -0.020, 0.010]
        leftFoot.scale = [1.1, 0.75, 1.2]
        rightFoot.scale = [1.1, 0.75, 1.2]
        leftLeg.addChild(leftFoot)
        rightLeg.addChild(rightFoot)

        // Oči + pusa (jen tvar/proporce)
        awakeEyeMaterial = SimpleMaterial(color: .black, roughness: 0.2, isMetallic: false)

        let leftEye = ModelEntity(
            mesh: .generateSphere(radius: 0.020),
            materials: [awakeEyeMaterial]
        )

        let rightEye = ModelEntity(
            mesh: .generateSphere(radius: 0.020),
            materials: [awakeEyeMaterial]
        )

        let mouth = ModelEntity(
            mesh: .generateBox(size: [0.018, 0.006, 0.003]),
            materials: [awakeEyeMaterial]
        )

        // "koutky" pusy – dva malé boxy
        let cornerMesh = MeshResource.generateBox(size: [0.006, 0.006, 0.003])
        let leftCorner = ModelEntity(mesh: cornerMesh, materials: [awakeEyeMaterial])
        let rightCorner = ModelEntity(mesh: cornerMesh, materials: [awakeEyeMaterial])

        leftCorner.name = "mouth_corner_left"
        rightCorner.name = "mouth_corner_right"

        // uložit reference
        self.mouthLeftCorner = leftCorner
        self.mouthRightCorner = rightCorner

        
        // ulož reference
        self.leftEyeEntity = leftEye
        self.rightEyeEntity = rightEye
        self.mouthEntity = mouth


        head.addChild(leftEye)
        head.addChild(rightEye)
        head.addChild(mouth)

        // koutky přidáme jako děti mouth (budou se hýbat spolu)
        mouth.addChild(leftCorner)
        mouth.addChild(rightCorner)

        // výchozí pozice koutků (v lokálním prostoru mouth)
        leftCorner.position = [-0.010, 0, 0]
        rightCorner.position = [0.010, 0, 0]

        
        // Umístění obličeje víc dopředu (na "čumáček" koule)
        leftEye.position = [-0.030, 0.002, 0.060]
        rightEye.position = [0.030, 0.002, 0.060]
        mouth.position = [0, -0.020, 0.072]

        self.mouthBaseTransform = mouth.transform
        
        // Anténky
        let leftAntenna = makeAntenna(material: material)
        let rightAntenna = makeAntenna(material: material)

        leftAntenna.position = [-0.030, 0.070, 0.000]
        rightAntenna.position = [0.030, 0.070, 0.000]

        // vytočení antének ven
        leftAntenna.transform.rotation = simd_quatf(angle: .pi / 10, axis: [0, 0, 1])
        rightAntenna.transform.rotation = simd_quatf(angle: -.pi / 10, axis: [0, 0, 1])

        head.addChild(leftAntenna)
        head.addChild(rightAntenna)

        // jemné "roztomilé" natočení paží dolů a ven
        leftArm.transform.rotation = simd_quatf(angle: .pi / 7, axis: [0, 0, -1])
        rightArm.transform.rotation = simd_quatf(angle: -.pi / 7, axis: [0, 0, -1])

        leftEye.name = "eye_left"
        rightEye.name = "eye_right"
        mouth.name = "mouth"
        
        
        super.init()
        addEffect(count: 20)
        updateAntennaGlowColor(currentTint)
        assembleCreature()
        playIdleAnimation()
        
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func updateAntennaGlowColor(_ color: UIColor) {
        let rkColor = UIColor(cgColor: color.cgColor) // ensures compatible cgColor

        func recurse(_ entity: Entity) {
            if entity.name == "antenna_glow", let light = entity as? PointLight {
                light.light.color = rkColor
            }
            for child in entity.children {
                recurse(child)
            }
        }

        recurse(self)
    }
    private func startIdleUpdates() {
        // počkej, než bude entita ve scéně
        guard let scene = self.scene else {
            DispatchQueue.main.async { [weak self] in
                self?.startIdleUpdates()
            }
            return
        }

        idleSubscription = scene.subscribe(to: SceneEvents.Update.self) { [weak self] event in
            guard let self else { return }
            if self.idlePaused { return } // NEW: pauza idle

            self.idleTime += Float(event.deltaTime)

            // --- TĚLO: jemné "dýchání" + mikro sway ---
            let breathe = sin(self.idleTime * 1.2) * 0.008          // nahoru/dolů
            let swayZ   = sin(self.idleTime * 0.9) * 0.05           // lehký náklon do stran
            let swayY   = sin(self.idleTime * 0.6) * 0.04           // lehký otočení

            var bodyT = self.bodyBaseTransform
            bodyT.translation.y += breathe
            bodyT.rotation = self.bodyBaseTransform.rotation
                * simd_quatf(angle: swayY, axis: [0, 1, 0])
                * simd_quatf(angle: swayZ, axis: [0, 0, 1])
            self.body.transform = bodyT

            // --- HLAVA: jemné rozhlížení + kývnutí ---
            let headYaw  = sin(self.idleTime * 0.75 + 0.4) * 0.18   // rozhlížení
            let headPitch = sin(self.idleTime * 1.05) * 0.07        // kývnutí
            let headRoll  = sin(self.idleTime * 0.85) * 0.06        // jemný náklon

            var headT = self.headBaseTransform
            // maličko "plave" s tělem
            headT.translation.y += sin(self.idleTime * 1.2) * 0.003
            headT.rotation = self.headBaseTransform.rotation
                * simd_quatf(angle: headYaw, axis: [0, 1, 0])
                * simd_quatf(angle: headPitch, axis: [1, 0, 0])
                * simd_quatf(angle: headRoll, axis: [0, 0, 1])
            self.head.transform = headT

            // --- RUCE: proti sobě, trochu nepravidelně ---
            let armSwing = sin(self.idleTime * 1.35) * 0.28
            let armSwing2 = sin(self.idleTime * 0.95 + 1.7) * 0.12   // druhá složka pro "neumělost"

            var lArmT = self.leftArmBaseTransform
            lArmT.rotation = self.leftArmBaseTransform.rotation
                * simd_quatf(angle: armSwing + armSwing2, axis: [1, 0, 0])
                * simd_quatf(angle: 0.06 * sin(self.idleTime * 1.1), axis: [0, 0, 1])
            self.leftArm.transform = lArmT

            var rArmT = self.rightArmBaseTransform
            rArmT.rotation = self.rightArmBaseTransform.rotation
                * simd_quatf(angle: -(armSwing * 0.95) + armSwing2, axis: [1, 0, 0])
                * simd_quatf(angle: -0.06 * sin(self.idleTime * 1.1), axis: [0, 0, 1])

            // Idle nebude přepisovat pravou ruku během mávání
            if !self.isWavingRight {
                self.rightArm.transform = rArmT
            }

        }
    }

    
    //Efekty
    func addEffect(count: Int = 30) {
        if effectRoot != nil { return }

        let root = Entity()
        root.position = [0, 0.02, 0]   // střed efektu (tělo)
        addChild(root)
        effectRoot = root

        particleParams.removeAll(keepingCapacity: true)
        effectTime = 0

        for i in 0..<count {
            let t = Float(i) / Float(max(count - 1, 1))

            // 🔹 MENŠÍ kuličky
            let radius = Float.random(in: 0.002...0.005)
                * (0.7 + 0.6 * (1.0 - t))

            let particle = ModelEntity(
                mesh: .generateSphere(radius: radius),
                materials: [material]
            )

            // 🔹 Orbit parametry
            let orbitRadius = Float.random(in: 0.06...0.12)
            let speed = Float.random(in: 0.8...1.8) * (Bool.random() ? 1 : -1)
            let phase = Float.random(in: 0...(2 * .pi))

            // 🔹 výška – od nohou až NAD HLAVU
            let yBase = Float.random(in: -0.08...0.18)

            let yAmp = Float.random(in: 0.01...0.04)
            let verticalSpeed = Float.random(in: 0.6...1.4)

            let param = ParticleParam(
                orbitRadius: orbitRadius,
                speed: speed,
                phase: phase,
                yBase: yBase,
                yAmp: yAmp,
                verticalSpeed: verticalSpeed
            )

            particleParams.append(param)

            // 🔹 počáteční pozice (aby byly hned vidět)
            let x0 = cos(phase) * orbitRadius
            let z0 = sin(phase) * orbitRadius
            particle.position = [x0, yBase, z0]

            root.addChild(particle)
        }

        startEffectUpdates()
    }


    private func startEffectUpdates() {
        guard effectSubscription == nil else { return }
        guard let root = effectRoot else { return }

        // počkej, až bude entita ve scéně
        guard let scene = self.scene else {
            DispatchQueue.main.async { [weak self] in
                self?.startEffectUpdates()
            }
            return
        }

        effectSubscription = scene.subscribe(to: SceneEvents.Update.self) { [weak self] event in
            guard let self, let root = self.effectRoot else { return }

            self.effectTime += Float(event.deltaTime)

            for (i, child) in root.children.enumerated() {
                guard i < self.particleParams.count else { continue }
                let p = self.particleParams[i]

                let a = self.effectTime * p.speed + p.phase

                // 🔁 orbit kolem osy Y
                let x = cos(a) * p.orbitRadius
                let z = sin(a) * p.orbitRadius

                // 🧬 HELIX – pohyb nahoru/dolů kolem HLAVY
                let yTravel = sin(self.effectTime * p.verticalSpeed + p.phase)
                let y = p.yBase
                    + yTravel * 0.12     // ← výška spirály (zvyš pro víc kolem antén)
                    + sin(self.effectTime * 1.8 + p.phase) * p.yAmp

                // jemné rozbití kruhu
                let wobble = 0.01 * sin(self.effectTime * 2.2 + Float(i))

                child.position = [x + wobble, y, z - wobble]
            }
        }
    }



    
}

private extension CreatureEntity {

    func assembleCreature() {
        addChild(body)

        // hlava větší a "posazená" blíž k tělu
        head.position = [0, 0.095, 0]
        body.addChild(head)

        // paže blíž k tělu a níž
        leftArm.position = [-0.060, 0.010, 0.000]
        rightArm.position = [0.060, 0.010, 0.000]

        // kratší nohy, blíž u sebe (a kvůli chodidlům lehce dopředu v Z)
        leftLeg.position = [-0.026, -0.075, 0.000]
        rightLeg.position = [0.026, -0.075, 0.000]

        body.addChild(leftArm)
        body.addChild(rightArm)
        body.addChild(leftLeg)
        body.addChild(rightLeg)
    }
}

extension CreatureEntity {

    func waveRightHand(duration: Float = 1.2, waves: Int = 3) {
        // když už mává, nespouštěj znovu
        guard waveSubscription == nil else { return }

        isWavingRight = true

        // uloží aktuální transform (bere v potaz i idle)
        rightArmWaveBase = rightArm.transform
        waveTime = 0

        startWaveUpdates(duration: max(duration, 0.2), waves: max(waves, 1))
    }


    func stopWave() {
        waveSubscription?.cancel()
        waveSubscription = nil

        rightArm.transform = rightArmWaveBase
        isWavingRight = false
    }


    private func startWaveUpdates(duration: Float, waves: Int) {

        // počkej, než bude entita ve scéně
        guard let scene = self.scene else {
            DispatchQueue.main.async { [weak self] in
                self?.startWaveUpdates(duration: duration, waves: waves)
            }
            return
        }

        let wavesF = Float(waves)

        waveSubscription = scene.subscribe(to: SceneEvents.Update.self) { [weak self] ev in
            guard let self else { return }

            self.waveTime += Float(ev.deltaTime)
            let t = min(self.waveTime / duration, 1.0) // 0..1

            // ease in/out
            let ease = t * t * (3 - 2 * t)

            // mávání: do strany (Z) + trochu dopředu/dozadu (X)
            let s = sin(t * wavesF * 2 * .pi)
            let angleZ = s * 0.55 * ease
            let angleX = sin(t * wavesF * 2 * .pi + .pi / 2) * 0.18 * ease

            var tr = self.rightArmWaveBase
            tr.rotation =
                self.rightArmWaveBase.rotation
                * simd_quatf(angle: angleZ, axis: [0, 0, 1])
                * simd_quatf(angle: angleX, axis: [1, 0, 0])

            // tohle je hlavní – tady se ruka reálně nastaví
            self.rightArm.transform = tr

            if t >= 1.0 {
                self.stopWave()
            }
        }
    }

}


extension CreatureEntity {

    func playIdleAnimation() {
        // aby se to nespustilo víckrát
        if idleSubscription != nil { return }

        // uložíme si "základní" transformy (tak jak jsou po assembleCreature)
        bodyBaseTransform = body.transform
        headBaseTransform = head.transform
        leftArmBaseTransform = leftArm.transform
        rightArmBaseTransform = rightArm.transform
        leftLegBaseTransform = leftLeg.transform
        rightLegBaseTransform = rightLeg.transform

        idleTime = 0

        startIdleUpdates()
    }

    // NEW: pauznout idle
    func pauseIdleAnimation() {
        idlePaused = true
    }

    // NEW: obnovit idle
    func resumeIdleAnimation() {
        idlePaused = false
    }
}

extension CreatureEntity {

    func playJumpAnimation() {
        let up = Transform(translation: [0, 0.15, 0])
        let down = Transform.identity

        body.move(to: up, relativeTo: self, duration: 0.3, timingFunction: .easeOut)
        body.move(to: down, relativeTo: self, duration: 0.3, timingFunction: .easeIn)
    }
}

extension CreatureEntity {

    func setColor(_ color: UIColor) {
        let alpha: CGFloat = 0.98
        material.color = .init(tint: color.withAlphaComponent(alpha), texture: nil)
        
        let skip: Set<String> = ["eye_left", "eye_right", "mouth"]


        applyMaterialRecursively(material, to: self, skippingNames: skip)

        //parts.forEach { $0.model?.materials = [material] }
        //effectRoot?.children.forEach {
        //    ($0 as? ModelEntity)?.model?.materials = [material]
        //}
        currentTint = color
        updateAntennaGlowColor(color)
        if isSleeping {
            let eyelidColor = color.withAlphaComponent(0.98)
            sleepEyeMaterial = SimpleMaterial(color: eyelidColor, roughness: 0.25, isMetallic: false)
            leftEyeEntity?.model?.materials = [sleepEyeMaterial]
            rightEyeEntity?.model?.materials = [sleepEyeMaterial]
        }


    }

}

// MARK: - Helpers

func makeCapsule(radius: Float, height: Float, material: Material) -> ModelEntity {
    let root = ModelEntity()

    let cylinder = ModelEntity(
        mesh: .generateCylinder(height: height, radius: radius),
        materials: [material]
    )

    let top = ModelEntity(
        mesh: .generateSphere(radius: radius),
        materials: [material]
    )

    let bottom = ModelEntity(
        mesh: .generateSphere(radius: radius),
        materials: [material]
    )

    top.position.y = height / 2
    bottom.position.y = -height / 2

    root.addChild(cylinder)
    root.addChild(top)
    root.addChild(bottom)

    return root
}

func makeAntenna(material: Material) -> ModelEntity {
    let root = ModelEntity()

    let stem = ModelEntity(
        mesh: .generateCylinder(height: 0.060, radius: 0.0045),
        materials: [material]
    )

    let tip = ModelEntity(
        mesh: .generateSphere(radius: 0.010),
        materials: [material]
    )
    tip.position.y = 0.035
    tip.name = "antenna_tip"

    // ---- GLOW LIGHT ----
    let glow = PointLight()
    glow.name = "antenna_glow"
    glow.position = tip.position

    // Tune these as you like:
    glow.light.intensity = 2500          // brighter = more glow
    glow.light.attenuationRadius = 0.20  // how far light reaches
    glow.light.color = .white            // will be updated to current color later

    root.addChild(stem)
    root.addChild(tip)
    root.addChild(glow)

    return root
}

private func applyMaterialRecursively(_ material: Material, to entity: Entity, skippingNames: Set<String> = []) {
    if skippingNames.contains(entity.name) { return }

    if let modelEntity = entity as? ModelEntity, modelEntity.model != nil {
        modelEntity.model?.materials = [material]
    }

    for child in entity.children {
        applyMaterialRecursively(material, to: child, skippingNames: skippingNames)
    }
}

extension CreatureEntity {

    func startWalk(stepRate: Float = 3.2, stride: Float = 0.018) {
        // už běží? tak nic
        guard walkSubscription == nil else { return }

        isWalking = true
        walkTime = 0

        // uložit base transformy (kdyby se startovalo bez idle)
        if leftLegBaseTransform == .identity { leftLegBaseTransform = leftLeg.transform }
        if rightLegBaseTransform == .identity { rightLegBaseTransform = rightLeg.transform }

        // počkej na scene
        guard let scene = self.scene else {
            DispatchQueue.main.async { [weak self] in
                self?.startWalk(stepRate: stepRate, stride: stride)
            }
            return
        }

        walkSubscription = scene.subscribe(to: SceneEvents.Update.self) { [weak self] ev in
            guard let self else { return }

            self.walkTime += Float(ev.deltaTime)
            let t = self.walkTime

            // kroková fáze 0..2π
            let phase = t * stepRate * 2 * .pi

            // nohy: střídavě (sin) + zvednutí (abs/cos)
            let legSwing = sin(phase) * stride              // dopředu/dozadu
            let lift = max(0, cos(phase)) * (stride * 0.9)  // zvednutí jen v "přední" části kroku

            // tělo: jemný bob
            let bob = abs(sin(phase)) * 0.006
            var bodyT = self.bodyBaseTransform
            bodyT.translation.y += bob
            self.body.transform = bodyT

            // levá noha
            var lLeg = self.leftLegBaseTransform
            lLeg.translation.z += legSwing
            lLeg.translation.y += lift
            lLeg.rotation = self.leftLegBaseTransform.rotation
                * simd_quatf(angle: -legSwing * 6.0, axis: [1, 0, 0]) // lehký "kolenní" pohyb
            self.leftLeg.transform = lLeg

            // pravá noha (proti fázi)
            var rLeg = self.rightLegBaseTransform
            rLeg.translation.z += -legSwing
            rLeg.translation.y += max(0, cos(phase + .pi)) * (stride * 0.9)
            rLeg.rotation = self.rightLegBaseTransform.rotation
                * simd_quatf(angle: legSwing * 6.0, axis: [1, 0, 0])
            self.rightLeg.transform = rLeg

            // ruce proti nohám (pokud zrovna nemáváš pravou)
            let arm = sin(phase) * 0.35
            var lArm = self.leftArmBaseTransform
            lArm.rotation = self.leftArmBaseTransform.rotation
                * simd_quatf(angle: -arm, axis: [1, 0, 0])
            self.leftArm.transform = lArm

            if !self.isWavingRight {
                var rArm = self.rightArmBaseTransform
                rArm.rotation = self.rightArmBaseTransform.rotation
                    * simd_quatf(angle: arm, axis: [1, 0, 0])
                self.rightArm.transform = rArm
            }
        }
    }

    func stopWalk() {
        walkSubscription?.cancel()
        walkSubscription = nil
        isWalking = false

        // návrat do base pozic (ať to nezůstane v půl kroku)
        leftLeg.transform = leftLegBaseTransform
        rightLeg.transform = rightLegBaseTransform
        leftArm.transform = leftArmBaseTransform
        if !isWavingRight { rightArm.transform = rightArmBaseTransform }
        body.transform = bodyBaseTransform
    }
}

extension CreatureEntity {

    func sleep() {
        guard !isSleeping else { return }
        isSleeping = true

        // oči jako "víčka" = aktuální barva tvora
        let eyelidColor = currentTint.withAlphaComponent(0.98)
        sleepEyeMaterial = SimpleMaterial(color: eyelidColor, roughness: 0.25, isMetallic: false)

        leftEyeEntity?.model?.materials = [sleepEyeMaterial]
        rightEyeEntity?.model?.materials = [sleepEyeMaterial]

        // (volitelně) pusu můžeš nechat černou, nebo taky přebarvit / schovat
        // mouthEntity?.model?.materials = [sleepEyeMaterial]

        showZZZ()
    }
    
    func setExpression(_ expression: Expression, animated: Bool = true) {
        guard let mouth = mouthEntity,
              let left = mouthLeftCorner,
              let right = mouthRightCorner
        else { return }

        currentExpression = expression

        // reset na base
        var mouthT = mouthBaseTransform
        var leftPos = left.position
        var rightPos = right.position
        var leftRot = simd_quatf(angle: 0, axis: [0,0,1])
        var rightRot = simd_quatf(angle: 0, axis: [0,0,1])

        switch expression {
        case .neutral:
            // čárka, bez ohybu
            leftPos.y = 0
            rightPos.y = 0
            mouthT.scale = [1.0, 1.0, 1.0]

        case .happy:
            // U: koutky výš, střed o chlup níž + lehké natočení koutků
            leftPos.y = 0.004
            rightPos.y = 0.004
            mouthT.translation.y -= 0.002

            leftRot = simd_quatf(angle: .pi/10, axis: [0,0,1])
            rightRot = simd_quatf(angle: -.pi/10, axis: [0,0,1])

        case .sad:
            // ∩: koutky níž, střed výš + opačné natočení koutků
            leftPos.y = -0.004
            rightPos.y = -0.004
            mouthT.translation.y += 0.002

            leftRot = simd_quatf(angle: -.pi/10, axis: [0,0,1])
            rightRot = simd_quatf(angle: .pi/10, axis: [0,0,1])
        }

        if animated {
            mouth.move(to: mouthT, relativeTo: mouth.parent, duration: 0.18, timingFunction: .easeInOut)

            var lt = left.transform
            lt.translation = leftPos
            lt.rotation = leftRot
            left.move(to: lt, relativeTo: mouth, duration: 0.18, timingFunction: .easeInOut)

            var rt = right.transform
            rt.translation = rightPos
            rt.rotation = rightRot
            right.move(to: rt, relativeTo: mouth, duration: 0.18, timingFunction: .easeInOut)
        } else {
            mouth.transform = mouthT
            left.position = leftPos
            right.position = rightPos
            left.transform.rotation = leftRot
            right.transform.rotation = rightRot
        }
    }


    func wakeUp() {
        guard isSleeping else { return }
        isSleeping = false

        leftEyeEntity?.model?.materials = [awakeEyeMaterial]
        rightEyeEntity?.model?.materials = [awakeEyeMaterial]

        hideZZZ()
    }
}
extension CreatureEntity {

    func showZZZ() {
        guard zzzRoot == nil else { return }

        let root = Entity()
        root.name = "zzz_root"

        // umístění nad hlavou (v lokálním prostoru creature)
        root.position = [0, 0.22, 0.02]
        addChild(root)
        zzzRoot = root

        // 3D text
        let mesh = MeshResource.generateText(
            "ZZZ",
            extrusionDepth: 0.002,
            font: .systemFont(ofSize: 0.08, weight: .bold),
            containerFrame: .zero,
            alignment: .center,
            lineBreakMode: .byWordWrapping
        )

        let mat = SimpleMaterial(color: .white.withAlphaComponent(0.95), roughness: 0.25, isMetallic: false)
        let textEntity = ModelEntity(mesh: mesh, materials: [mat])
        textEntity.scale = [0.5, 0.5, 0.5] // doladíš velikost
        root.addChild(textEntity)

        startZZZUpdates()
    }

    func hideZZZ() {
        zzzSubscription?.cancel()
        zzzSubscription = nil
        zzzRoot?.removeFromParent()
        zzzRoot = nil
        zzzTime = 0
    }

    func startZZZUpdates() {
        guard zzzSubscription == nil else { return }
        guard let scene = self.scene else {
            DispatchQueue.main.async { [weak self] in self?.startZZZUpdates() }
            return
        }

        zzzSubscription = scene.subscribe(to: SceneEvents.Update.self) { [weak self] ev in
            guard let self, let root = self.zzzRoot else { return }
            self.zzzTime += Float(ev.deltaTime)

            // jemné plavání nahoru/dolů + lehký sway
            let bob = sin(self.zzzTime * 1.6) * 0.01
            let sway = sin(self.zzzTime * 1.1) * 0.10

            var t = root.transform
            t.translation.y = 0.22 + bob
            t.rotation = simd_quatf(angle: sway, axis: [0, 1, 0])
            root.transform = t
        }
    }
}


// MARK: - Crying system (tears)
extension CreatureEntity {

    func startCrying() {
        guard !isCrying else { return }
        isCrying = true

        // volitelně: výraz
        setExpression(.sad)

        if cryRoot == nil {
            let root = Entity()
            root.name = "cry_root"

            // ✅ slzy patří k hlavě (lokální souřadnice budou sedět)
            head.addChild(root)
            root.position = .zero
            cryRoot = root

            // ✅ Unlit = vždycky viditelné (neřeší světla)
            let tearMat = UnlitMaterial(color: UIColor.systemBlue.withAlphaComponent(0.64))

            // trošku větší, ať to fakt vidíš
            for i in 0..<16 {
                let tear = ModelEntity(mesh: .generateSphere(radius: 0.006), materials: [tearMat])
                tear.name = "tear_\(i)"
                tear.isEnabled = false // ✅ důležité: první frame je spawnne
                root.addChild(tear)
            }
        }

        startCryUpdates()
    }

    func stopCrying() {
        guard isCrying else { return }
        isCrying = false

        crySubscription?.cancel()
        crySubscription = nil
        cryTime = 0

        // schovej slzy
        cryRoot?.children.forEach { $0.isEnabled = false }
    }

    private func startCryUpdates() {
        guard crySubscription == nil else { return }

        // počkej na scene (když se volá moc brzo)
        guard let scene = self.scene else {
            DispatchQueue.main.async { [weak self] in self?.startCryUpdates() }
            return
        }

        // ✅ pozice očí v lokálním prostoru HLAVY
        // DŮLEŽITÉ: posuň Z víc dopředu, ať nejsou uvnitř hlavy (occlusion)
        let leftEyeLocal  = SIMD3<Float>(-0.030, 0.002, 0.085)
        let rightEyeLocal = SIMD3<Float>( 0.030, 0.002, 0.085)

        crySubscription = scene.subscribe(to: SceneEvents.Update.self) { [weak self] ev in
            guard let self, let cryRoot = self.cryRoot else { return }
            guard self.isCrying else { return }

            let dt = Float(ev.deltaTime)
            self.cryTime += dt

            for (idx, child) in cryRoot.children.enumerated() {
                guard let tear = child as? ModelEntity else { continue }

                // spawn
                if !tear.isEnabled {
                    tear.isEnabled = true

                    let fromLeft = (idx % 2 == 0)
                    let base = fromLeft ? leftEyeLocal : rightEyeLocal

                    // jitter
                    let jitterX = Float.random(in: -0.004...0.004)
                    let jitterY = Float.random(in: -0.002...0.002)

                    tear.position = base + SIMD3<Float>(jitterX, jitterY, 0)
                    continue
                }

                // padání dolů + lehký drift
                tear.position.y -= dt * 0.10
                tear.position.x += sin(self.cryTime * 7 + Float(idx)) * dt * 0.01

                // reset pod hlavou
                if tear.position.y < -0.12 {
                    tear.isEnabled = false
                }
            }
        }
    }
}





private struct ParticleParam {
    var orbitRadius: Float
    var speed: Float
    var phase: Float
    var yBase: Float
    var yAmp: Float
    var verticalSpeed: Float
}

