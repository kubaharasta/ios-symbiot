//
//  PhoneConnector.swift
//  Symbiot
//
//  Created by Jakub Harašta on 22.01.2026.
//
import SwiftUI
import WatchConnectivity

class PhoneConnector: NSObject, WCSessionDelegate, PhoneConnecting {
    
    private var session: WCSession
    private var dataManager: DataManaging
    
    init(session: WCSession = .default, dataManager: DataManaging) {
        self.session = session
        self.dataManager = dataManager
        super.init()
        self.session.delegate = self
        self.session.activate()
    }
    
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: (any Error)?) {
        
        if let error = error {
            print("WatchConnectivity activation failed: \(error.localizedDescription)")
        } else {
            print("WatchConnectivity activated successfully. State: \(activationState.rawValue)")
        }

    }
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        print("📩 Message from iPhone: \(message)")
        
        // Expect RGB components of the current symbiot color from iPhone
        if let red = message["symbiotColorRed"] as? Double,
           let green = message["symbiotColorGreen"] as? Double,
           let blue = message["symbiotColorBlue"] as? Double {
            Task { @MainActor in
                WatchObservableColors.shared.primary = Color(
                    red: red,
                    green: green,
                    blue: blue
                )
            }
        }
    }
    
}
