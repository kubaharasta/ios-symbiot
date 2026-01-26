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
        
        // Activate on main thread to avoid crashes during initialization
        if Thread.isMainThread {
            self.session.activate()
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.session.activate()
            }
        }
    }
    
    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: (any Error)?) {
        
        if let error = error {
            print("WatchConnectivity activation failed: \(error.localizedDescription)")
        } else {
            print("WatchConnectivity activated successfully. State: \(activationState.rawValue)")
        }

    }
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        print("Message from iPhone: \(message)")
        handleIncomingData(message)
    }
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any], replyHandler: @escaping ([String : Any]) -> Void) {
        print("Message from iPhone (with reply handler): \(message)")
        handleIncomingData(message)
        // Send an empty reply to acknowledge receipt
        replyHandler([:])
    }
    
    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String : Any]) {
        print("Application context from iPhone: \(applicationContext)")
        handleIncomingData(applicationContext)
    }
    
    private func handleIncomingData(_ data: [String: Any]) {
        // Expect RGB components of the current symbiot color from iPhone
        if let red = data["symbiotColorRed"] as? Double,
           let green = data["symbiotColorGreen"] as? Double,
           let blue = data["symbiotColorBlue"] as? Double {
            Task { @MainActor in
                WatchObservableColors.shared.primary = Color(
                    red: red,
                    green: green,
                    blue: blue
                )
            }
        }
        
        // Handle stats updates from iPhone
        if let isStatsUpdate = data["statsUpdate"] as? Bool, isStatsUpdate,
           let hunger = data["hunger"] as? Double,
           let energy = data["energy"] as? Double,
           let happiness = data["happiness"] as? Double,
           let cleanliness = data["cleanliness"] as? Double {
            Task { @MainActor in
                print("Received stats update from iPhone: hunger=\(hunger), energy=\(energy), happiness=\(happiness), cleanliness=\(cleanliness)")
                // Get or create symbiot on watch
                var symbiot = self.dataManager.fetchSymbiot()
                if symbiot == nil {
                    print("No symbiot found on watch, creating one...")
                    symbiot = self.dataManager.createSymbiot(name: nil)
                }
                
                if let symbiot = symbiot {
                    self.dataManager.updateSymbiotStats(
                        symbiot,
                        hunger: hunger,
                        energy: energy,
                        happiness: happiness,
                        cleanliness: cleanliness
                    )
                    
                    // Explicitly save to ensure data is persisted
                    self.dataManager.saveSymbiot(symbiot)
                    
                    print("Updated watch symbiot stats - hunger=\(hunger), energy=\(energy), happiness=\(happiness), cleanliness=\(cleanliness)")
                    
                    // Notify UI to refresh on main thread
                    DispatchQueue.main.async {
                        NotificationCenter.default.post(name: NSNotification.Name("WatchStatsUpdated"), object: nil)
                        print("Posted WatchStatsUpdated notification")
                    }
                } else {
                    print("Failed to create or fetch symbiot on watch")
                }
            }
        }
    }
    
    // MARK: - Outgoing actions to iPhone
    
    func sendAction(_ action: String) {
        guard WCSession.isSupported() else {
            print("WCSession not supported, cannot send action")
            return
        }
        
        guard session.activationState == .activated else {
            print("WCSession not activated yet on watch (state: \(session.activationState.rawValue)), cannot send action")
            return
        }
        
        print("Sending action '\(action)' to iPhone...")
        let payload: [String: Any] = ["action": action]
        
        if session.isReachable {
            session.sendMessage(payload, replyHandler: nil) { error in
                print("Failed to send action \(action) to iPhone: \(error.localizedDescription)")
            }
        } else {
            do {
                try session.updateApplicationContext(payload)
                print("Action '\(action)' sent via application context (iPhone not reachable)")
            } catch {
                print("Failed to update application context with action \(action): \(error.localizedDescription)")
            }
        }
    }
    
    func requestStats() {
        guard WCSession.isSupported() else {
            print("WCSession not supported, cannot request stats")
            return
        }
        
        guard session.activationState == .activated else {
            print("WCSession not activated yet on watch (state: \(session.activationState.rawValue))")
            return
        }
        
        print("Requesting stats from iPhone...")
        let payload: [String: Any] = ["requestStats": true]
        
        if session.isReachable {
            session.sendMessage(payload, replyHandler: nil) { error in
                print("Failed to request stats from iPhone: \(error.localizedDescription)")
            }
        } else {
            do {
                try session.updateApplicationContext(payload)
                print("Stats request sent via application context (watch not reachable)")
            } catch {
                print("Failed to update application context with stats request: \(error.localizedDescription)")
            }
        }
    }
    
}
