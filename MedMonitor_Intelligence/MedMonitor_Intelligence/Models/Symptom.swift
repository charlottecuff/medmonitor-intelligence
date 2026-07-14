//
//  Symptom.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 14/07/2026.
//

import Foundation

/* - Symptom Type
 A fixed set of CVD-relevant symptoms, so entries from users
 can be meaningfully counted/correlated, this stops typos from
 not getting included as symptons. */
enum SymptomType: String, Codable, Equatable, CaseIterable, Hashable {
    case chestPain = "chest_pain"
    case dizziness = "dizziness"
    case shortnessOfBreath = "shortness_of_breath"
    case palpitations = "palpitations"
    case fatigue = "fatigue"
    case nausea = "nausea"
    case swelling = "swelling"
    case other = "other"

    var displayName: String {
        switch self {
        case .chestPain: return "Chest Pain"
        case .dizziness: return "Dizziness"
        case .shortnessOfBreath: return "Shortness of Breath"
        case .palpitations: return "Palpitations"
        case .fatigue: return "Fatigue"
        case .nausea: return "Nausea"
        case .swelling: return "Swelling"
        case .other: return "Other"
        }
    }
}

struct Symptom: Identifiable, Codable {
    let id: UUID
    let userId: UUID
    let timestamp: Date
    var type: SymptomType
    var severity: Int          // 1 (mild) – 5 (severe)
    var note: String

    init(id: UUID = UUID(), userId: UUID, timestamp: Date = Date(),
         type: SymptomType, severity: Int, note: String = "") {
        self.id = id
        self.userId = userId
        self.timestamp = timestamp
        self.type = type
        self.severity = severity
        self.note = note
    }

    // label for the severity number, for display
    var severityDescription: String {
        Symptom.severityLabel(for: severity)
    }

    static func severityLabel(for severity: Int) -> String {
        switch severity {
        case ..<2: return "Mild"
        case 2..<4: return "Moderate"
        default: return "Severe"
        }
    }


    // Flags user imports worth visually highlighting in a list/timeline
    var isSevere: Bool {
        severity >= 4
    }
}

