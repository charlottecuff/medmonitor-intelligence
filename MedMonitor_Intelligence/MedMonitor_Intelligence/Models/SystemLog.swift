//
//  SystemLog.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 19/04/2026.
//
//  Records system events for audit and debugging.
//  Healthcare apps require traceability, this log provides evidence
//  of what actions occurred and when (e.g. login, data access, risk calculation).

import Foundation

struct SystemLog: Identifiable, Codable {
    var id: UUID
    var timestamp: Date
    var eventType: String
    var details: String

    init(id: UUID = UUID(), timestamp: Date = Date(), eventType: String, details: String) {
        self.id = id
        self.timestamp = timestamp
        self.eventType = eventType
        self.details = details
    }
}
