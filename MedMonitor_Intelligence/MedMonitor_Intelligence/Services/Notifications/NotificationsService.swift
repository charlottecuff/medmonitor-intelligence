//
//  NotificationsService.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 15/07/2026.
//

import Foundation
import UserNotifications

final class NotificationService: NotificationServiceProtocol {
    
    private let center = UNUserNotificationCenter.current()
    
    // - Request Permission
    func requestPermission() async throws -> Bool {
        try await center.requestAuthorization(options: [.alert, .sound, .badge])
    }
    // - Schedule Reminders
    // One notification request per scheduled time, repeating daily.
    func scheduleReminders(for medication: Medication) async {
        // Clear any existing reminders for this medication first, so
        // editing times doesn't leave old, stale reminders still firing
        // alongside the new ones.
        cancelReminders(for: medication.id)
        
        for (index, time) in medication.scheduledTimes.enumerated() {
            let content = UNMutableNotificationContent()
            content.title = "Medication Reminder"
            content.body = "Time to take \(medication.name) (\(medication.dosage))"
            content.sound = .default
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
            let identifier = identifier(for: medication.id, index: index)
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            
            try? await center.add(request)
        }
    }
    
    // - Cancel Reminders
    func cancelReminders(for medicationId: UUID) {
        center.getPendingNotificationRequests { requests in
            let identifiersToRemove = requests
                .map { $0.identifier }
                .filter { $0.hasPrefix("medication-\(medicationId.uuidString)") }
            self.center.removePendingNotificationRequests(withIdentifiers: identifiersToRemove)
        }
    }

    private func identifier(for medicationId: UUID, index: Int) -> String {
        "medication-\(medicationId.uuidString)-\(index)"
    }
}

