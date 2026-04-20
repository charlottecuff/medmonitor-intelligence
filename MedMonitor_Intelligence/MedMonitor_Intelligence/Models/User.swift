//
//  User.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 19/04/2026.
//

import Foundation


struct User: Identifiable {
    var id: UUID
    var firstName: String
    var surname: String
    var email: String
    var passwordHash: String
    
    init(id: UUID = UUID(), firstName: String, surname: String, email: String, passwordHash: String) {
        self.id = id
        self.firstName = firstName
        self.surname = surname
        self.email = email
        self.passwordHash = passwordHash
    }
}