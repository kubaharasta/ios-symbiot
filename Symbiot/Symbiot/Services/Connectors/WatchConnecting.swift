//
//  WatchConnecting.swift
//  Symbiot
//
//  Created by Jakub Harašta on 22.01.2026.
//

import WatchConnectivity

protocol WatchConnecting {
    func session(_ session: WCSession, didReceiveMessage message: [String : Any])
    func sendPrimaryColor(red: Double, green: Double, blue: Double)
    func sendCurrentStatsToWatch()
}
