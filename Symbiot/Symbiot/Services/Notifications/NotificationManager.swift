//
//  NotificationManager.swift
//  Symbiot
//
//  Created by Auto on 23.01.2026.
//

import Foundation
import UserNotifications

#if os(iOS)
final class NotificationManager: NotificationManaging {
    static let shared = NotificationManager()
    
    private let center = UNUserNotificationCenter.current()
    
    private enum NotificationIdentifier {
        static let hungerWarning = "symbiot.hunger.warning"
        static let hungerCritical = "symbiot.hunger.critical"
    }
    
    private enum HungerThreshold {
        static let warning: Double = 40.0
        static let critical: Double = 20.0
    }
    
    func requestAuthorization() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            return granted
        } catch {
            print("Error requesting notification authorization: \(error.localizedDescription)")
            return false
        }
    }
    
    func scheduleHungerNotification(for hungerLevel: Double, previousHunger: Double?) {
        // Cancel existing notifications if hunger increased above thresholds
        if let previous = previousHunger {
            if previous <= HungerThreshold.critical && hungerLevel > HungerThreshold.critical {
                cancelNotification(identifier: NotificationIdentifier.hungerCritical)
            }
            if previous <= HungerThreshold.warning && hungerLevel > HungerThreshold.warning {
                cancelNotification(identifier: NotificationIdentifier.hungerWarning)
            }
        }
        
        // Schedule warning notification at 40%
        if hungerLevel <= HungerThreshold.warning && (previousHunger == nil || previousHunger! > HungerThreshold.warning) {
            scheduleNotification(
                identifier: NotificationIdentifier.hungerWarning,
                title: "I'm getting peckish...",
                body: "Your Symbiot needs food soon!",
                delay: 1.0
            )
        }
        
        // Schedule critical notification at 20%
        if hungerLevel <= HungerThreshold.critical && (previousHunger == nil || previousHunger! > HungerThreshold.critical) {
            scheduleNotification(
                identifier: NotificationIdentifier.hungerCritical,
                title: "I'm starving!",
                body: "Your Symbiot desperately needs food!",
                delay: 1.0
            )
        }
    }
    
    private func scheduleNotification(identifier: String, title: String, body: String, delay: TimeInterval) {
        
        let isNotificationsEnabled = UserDefaults.standard.bool(forKey: "allowNotifications")
        
        guard isNotificationsEnabled else {
            print("🔕 Notifikace jsou v nastavení Symbiota vypnuty.")
            return
        }
        
        // Ensure delay is at least 1 second (UNTimeIntervalNotificationTrigger requires > 0)
        let safeDelay = max(1.0, delay)
        
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: safeDelay, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        
        center.add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error.localizedDescription)")
            }
        }
    }
    
    private func cancelNotification(identifier: String) {
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        center.removeDeliveredNotifications(withIdentifiers: [identifier])
    }
    
    func cancelAllNotifications() {
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }
    
    func cancelHungerNotifications() {
        cancelNotification(identifier: NotificationIdentifier.hungerWarning)
        cancelNotification(identifier: NotificationIdentifier.hungerCritical)
    }
    
    func sendConfirmationNotification() {
        scheduleNotification(
            identifier: "symbiot.settings.confirmation",
            title: "Notifications Active",
            body: "Your Symbiot can now reach out to you!",
            delay: 5.0
        )
    }
}
#else
final class NotificationManager: NotificationManaging {
    static let shared = NotificationManager()
    
    func requestAuthorization() async -> Bool { return false }
    func scheduleHungerNotification(for hungerLevel: Double, previousHunger: Double?) {}
    func cancelAllNotifications() {}
    func cancelHungerNotifications() {}
}
#endif


