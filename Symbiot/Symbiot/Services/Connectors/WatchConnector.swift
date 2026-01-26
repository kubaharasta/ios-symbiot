//
//  WatchConnector.swift
//  Symbiot
//
//  Created by Jakub Harašta on 22.01.2026.
//

import WatchConnectivity

class WatchConnector: NSObject, WCSessionDelegate, WatchConnecting {
    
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
    
    func sessionDidBecomeInactive(_ session: WCSession) {
        
    }
    
    func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        print("📩 Message from Watch: \(message)")
    }
    
    /// Sends the current primary symbiot color to the paired Apple Watch.
    func sendPrimaryColor(red: Double, green: Double, blue: Double) {
        guard WCSession.isSupported(), session.isPaired, session.isWatchAppInstalled else {
            return
        }
        
        let message: [String: Any] = [
            "symbiotColorRed": red,
            "symbiotColorGreen": green,
            "symbiotColorBlue": blue
        ]
        
        if session.isReachable {
            session.sendMessage(message, replyHandler: nil, errorHandler: { error in
                print("❌ Failed to send color to watch: \(error.localizedDescription)")
            })
        } else {
            do {
                try session.updateApplicationContext(message)
            } catch {
                print("❌ Failed to update application context for watch: \(error.localizedDescription)")
            }
        }
    }
    
    
}
