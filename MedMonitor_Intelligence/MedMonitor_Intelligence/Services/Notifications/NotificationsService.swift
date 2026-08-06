//
//  NotificationsService.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 15/07/2026.
//
//   NotificationsService:
//       - wraps UNUserNotificationCenter to manage local notifications, conforming to NotificationServiceProtocol
//      Medication reminders — scheduleReminders(for:) clears any existing reminders for a medication then schedules one repeating daily notification per scheduled dose time; cancelReminders(for:) removes them by ID prefix.
//      Health check-in reminder — a single separate daily nudge (scheduleHealthCheckReminder/cancelHealthCheckReminder) prompting the user to log symptoms or blood pressure, since that data isn't available via HealthKit.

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

    // - Health Check Reminder
    // A single daily reminder, separate from medication reminders, nudging
    // the user to log a symptom or their blood pressure. Both things the
    // app has no other way of finding out about, since neither is
    // something HealthKit can supply on its own discused in chapter 4.
    private let healthCheckIdentifier = "health-check-reminder"

    func scheduleHealthCheckReminder(at time: DateComponents) async {
        cancelHealthCheckReminder()

        let content = UNMutableNotificationContent()
        content.title = "Health Check-In"
        content.body = "Take a moment to log any symptoms or your blood pressure today."
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
        let request = UNNotificationRequest(identifier: healthCheckIdentifier, content: content, trigger: trigger)

        try? await center.add(request)
    }

    func cancelHealthCheckReminder() {
        center.removePendingNotificationRequests(withIdentifiers: [healthCheckIdentifier])
    }
}

