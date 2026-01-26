//
//  PhoneConnecting.swift
//  Symbiot
//
//  Created by Jakub Harašta on 22.01.2026.
//

import WatchConnectivity

protocol PhoneConnecting {
    func session(_ session: WCSession, didReceiveMessage message: [String : Any])
    
    /// Sends a user interaction from the watch to the iPhone app.
    /// Expected actions: "feed", "play", "pet", "wash".
    func sendAction(_ action: String)
    
    /// Requests current stats from the iPhone app.
    func requestStats()
}
