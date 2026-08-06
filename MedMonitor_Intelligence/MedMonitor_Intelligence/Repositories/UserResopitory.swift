//
//  UserRepository.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 20/04/2026.
//
//  Abstracts Core Data operations for the User model.
//  ViewModels call this with plain User structs
//  — they never touch NSManagedObjectContext or UserEntity directly.
//  This separation makes the code testable and maintainable.

import Foundation
import CoreData

final class UserRepository {

    private let persistenceService: PersistenceService

    init(persistenceService: PersistenceService) {
        self.persistenceService = persistenceService
    }

    // - Save
    // Converts a User struct into a UserEntity and persists it to Core Data.
    func save(user: User) {
        let context = persistenceService.viewContext
        let entity = UserEntity(context: context)
        entity.id = user.id
        entity.firstName = user.firstName
        entity.surname = user.surname
        entity.email = user.email
        entity.createdAt = user.createdAt
        entity.consentGivenAt = user.consentGivenAt
        persistenceService.saveContext()
    }

    // - Fetch by Email
    // Looks up a user by email address. Returns nil if no match found.
    func fetchByEmail(email: String) -> User? {
        let context = persistenceService.viewContext
        let request: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        request.predicate = NSPredicate(format: "email == %@", email)
        request.fetchLimit = 1

        guard let entity = try? context.fetch(request).first else {
            return nil
        }
        return mapToUser(entity: entity)
    }

    // - Fetch by ID
    func fetchById(id: UUID) -> User? {
        let context = persistenceService.viewContext
        let request: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1

        guard let entity = try? context.fetch(request).first else {
            return nil
        }
        return mapToUser(entity: entity)
    }

    // - Delete
    func delete(email: String) {
        let context = persistenceService.viewContext
        let request: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        request.predicate = NSPredicate(format: "email == %@", email)

        if let entities = try? context.fetch(request) {
            for entity in entities {
                context.delete(entity)
            }
            persistenceService.saveContext()
        }
    }

    // - Private Mapper
    // Converts a Core Data entity into a clean Swift struct.
    private func mapToUser(entity: UserEntity) -> User {
        User(
            id: entity.id ?? UUID(),
            firstName: entity.firstName ?? "",
            surname: entity.surname ?? "",
            email: entity.email ?? "",
            createdAt: entity.createdAt ?? Date(),
            consentGivenAt: entity.consentGivenAt ?? Date()
        )
    }
}
