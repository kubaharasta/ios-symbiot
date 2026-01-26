//
//  NotificationManaging.swift
//  Symbiot
//
//  Created by Auto on 23.01.2026.
//

import Foundation

protocol NotificationManaging {
    func requestAuthorization() async -> Bool
    func scheduleHungerNotification(for hungerLevel: Double, previousHunger: Double?)
    func cancelAllNotifications()
    func cancelHungerNotifications()
    func sendConfirmationNotification()
}
