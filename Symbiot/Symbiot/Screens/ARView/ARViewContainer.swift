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

    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)

        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal]
        arView.session.run(config)

        let anchor = AnchorEntity(plane: .horizontal)
        let creature = CreatureEntity()
        creature.position = [0, 0.1, 0]
        anchor.addChild(creature)
        
        arView.scene.addAnchor(anchor)

        viewModel.creature = creature
        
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
}



