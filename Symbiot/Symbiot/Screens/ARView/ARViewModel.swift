//
//  ARViewModel.swift
//  Symbiot
//
//  Created by Michaela Farlíková on 15.01.2026.
//

import Foundation
import Combine
import RealityKit
final class ARViewModel: ObservableObject {
    
    @Published var creatureAnchor: AnchorEntity?
    var objectWillChange: ObservableObjectPublisher //Pokud mi někdo vysvětlí co tohle dělá, budu rád XD
    
    init() {
        self.objectWillChange = ObjectWillChangePublisher()
    }
    
    var creature: CreatureEntity? //tohle by mělo být spíš ve state, ale už jsem to měl takhle todo: předělat
}


