//
//  MedicationScheldule.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 19/04/2026.
//
// these two structs work together to create a medication reminder feature discused in
// section 4.6.3

import Foundation

// - Dose Status
enum DoseStatus: String, Codable, Equatable {
    case taken = "taken"
    case missed = "missed"
}

// the user's medication
struct Medication: Identifiable, Codable {
    let id: UUID
    let userId: UUID
    var name: String
    var dosage: String              // e.g. "10mg" — free text, since units vary widely
    var scheduledTimes: [DateComponents]  // times of day, e.g. 08:00 and 20:00
    var isActive: Bool
    var startDate: Date
    var notes: String

    init(id: UUID = UUID(), userId: UUID, name: String, dosage: String,
         scheduledTimes: [DateComponents], isActive: Bool = true,
         startDate: Date = Date(), notes: String = "") {
        self.id = id
        self.userId = userId
        self.name = name
        self.dosage = dosage
        self.scheduledTimes = scheduledTimes
        self.isActive = isActive
        self.startDate = startDate
        self.notes = notes
    }

    // making the data time readable "8:00 AM, 8:00 PM"
    var scheduledTimesDescription: String {
        scheduledTimes
            .map { Medication.timeLabel(for: $0) }
            .filter { !$0.isEmpty }
            .joined(separator: ", ")
    }
    static func timeLabel(for components: DateComponents) -> String {
        guard let hour = components.hour, let minute = components.minute else { return "" }
        var dc = DateComponents()
        dc.hour = hour
        dc.minute = minute
        guard let date = Calendar.current.date(from: dc) else { return "" }
        return date.formatted(date: .omitted, time: .shortened)
    }

    
}

// this is a struct that is used to log if the user has taken the medication.
struct MedicationLog: Identifiable, Codable {
    let id: UUID
    let medicationId: UUID
    let userId: UUID
    let scheduledTime: Date      // the specific date+time this dose was due
    var status: DoseStatus
    let loggedAt: Date           // when the user actually marked it

    init(id: UUID = UUID(), medicationId: UUID, userId: UUID,
         scheduledTime: Date, status: DoseStatus, loggedAt: Date = Date()) {
        self.id = id
        self.medicationId = medicationId
        self.userId = userId
        self.scheduledTime = scheduledTime
        self.status = status
        self.loggedAt = loggedAt
    }
}



