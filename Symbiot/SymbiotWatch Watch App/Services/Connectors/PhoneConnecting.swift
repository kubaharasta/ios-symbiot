//
//  PhoneConnecting.swift
//  Symbiot
//
//  Created by Jakub Harašta on 22.01.2026.
//

import WatchConnectivity

protocol PhoneConnecting {
    func session(_ session: WCSession, didReceiveMessage message: [String : Any])
    
}
