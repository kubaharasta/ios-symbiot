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
    
    func sessionDidBecomeInactive(_ session: WCSession) {
        
    }
    
    func sessionDidDeactivate(_ session: WCSession) {
        session.activate()
    }
    
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        print("Message from Watch: \(message)")
        handleWatchData(message)
    }
    
    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String : Any]) {
        print("Application context from Watch: \(applicationContext)")
        handleWatchData(applicationContext)
    }
    
    private func handleWatchData(_ data: [String: Any]) {
        // Handle high-level actions coming from the watch (feed, play, pet, wash)
        if let action = data["action"] as? String {
            handleWatchAction(named: action)
        }
        
        // Handle stats request from watch
        if let isRequest = data["requestStats"] as? Bool, isRequest {
            print("Watch requested stats, sending current stats...")
            sendCurrentStatsToWatch()
        }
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
                print("Failed to send color to watch: \(error.localizedDescription)")
            })
        } else {
            do {
                try session.updateApplicationContext(message)
            } catch {
                print("Failed to update application context for watch: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Private helpers
    
    private func handleWatchAction(named action: String) {
        DispatchQueue.main.async {
            guard let symbiot = self.dataManager.fetchSymbiot(),
                  let state = symbiot.state else { return }
            
            var newHunger: Double? = nil
            var newHappiness: Double? = nil
            var newCleanliness: Double? = nil
            
            switch action {
            case "feed":
                newHunger = min(100.0, state.currentHunger + 20.0)
            case "play":
                newHappiness = min(100.0, state.currentHappiness + 15.0)
            case "pet":
                newHappiness = min(100.0, state.currentHappiness + 10.0)
            case "wash":
                newCleanliness = min(100.0, state.currentCleanliness + 20.0)
            default:
                return
            }
            
            self.dataManager.updateSymbiotStats(
                symbiot,
                hunger: newHunger,
                energy: nil,
                happiness: newHappiness,
                cleanliness: newCleanliness
            )
            
            // Send updated stats back to watch so it can update its UI
            self.sendStatsToWatch(
                hunger: newHunger ?? state.currentHunger,
                energy: state.currentEnergy,
                happiness: newHappiness ?? state.currentHappiness,
                cleanliness: newCleanliness ?? state.currentCleanliness
            )
        }
    }
    
    private func sendStatsToWatch(hunger: Double, energy: Double, happiness: Double, cleanliness: Double) {
        guard WCSession.isSupported() else {
            print("WCSession not supported on iPhone")
            return
        }
        
        guard session.activationState == .activated else {
            print("WCSession not activated yet (state: \(session.activationState.rawValue))")
            return
        }
        
        guard session.isPaired, session.isWatchAppInstalled else {
            print("Watch not paired or app not installed (paired: \(session.isPaired), installed: \(session.isWatchAppInstalled))")
            return
        }
        
        let message: [String: Any] = [
            "statsUpdate": true,
            "hunger": hunger,
            "energy": energy,
            "happiness": happiness,
            "cleanliness": cleanliness
        ]
        
        if session.isReachable {
            session.sendMessage(message, replyHandler: nil, errorHandler: { error in
                print("Failed to send stats to watch: \(error.localizedDescription)")
            })
        } else {
            do {
                try session.updateApplicationContext(message)
                print("Stats sent to watch via application context")
            } catch {
                print("Failed to update application context with stats: \(error.localizedDescription)")
            }
        }
    }
    
    func sendCurrentStatsToWatch() {
        guard let symbiot = dataManager.fetchSymbiot(),
              let state = symbiot.state else {
            print("Cannot send stats to watch: no symbiot or state found")
            return
        }
        
        print("Sending stats to watch: hunger=\(state.currentHunger), energy=\(state.currentEnergy), happiness=\(state.currentHappiness), cleanliness=\(state.currentCleanliness)")
        sendStatsToWatch(
            hunger: state.currentHunger,
            energy: state.currentEnergy,
            happiness: state.currentHappiness,
            cleanliness: state.currentCleanliness
        )
    }
    
    
}
