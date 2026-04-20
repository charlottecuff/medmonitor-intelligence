//
//  Achievement.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 20/04/2026.
//
//  Represents a gamification badge the user can earn.
//  Used by the gamification.

import Foundation

struct Achievement: Identifiable, Codable {
    var id: UUID
    var title: String
    var earnedDate: Date?
    var isEarned: Bool

    init(id: UUID = UUID(), title: String, earnedDate: Date? = nil, isEarned: Bool = false) {
        self.id = id
        self.title = title
        self.earnedDate = earnedDate
        self.isEarned = isEarned
    }
}
