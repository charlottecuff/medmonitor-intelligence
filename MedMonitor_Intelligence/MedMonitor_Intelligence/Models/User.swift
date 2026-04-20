//
//  User.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 19/04/2026.
//
//  Lightweight user model used across Views and ViewModels.
//  Password is never stored here. it lives only in the Keychain.
//  This struct converts to/from UserEntity (Core Data) via the Repository.

import Foundation

struct User: Identifiable, Codable {
    var id: UUID
    var firstName: String
    var surname: String
    var email: String
    var createdAt: Date

    init(id: UUID = UUID(), firstName: String, surname: String, email: String, createdAt: Date = Date()) {
        self.id = id
        self.firstName = firstName
        self.surname = surname
        self.email = email
        self.createdAt = createdAt
    }
}
