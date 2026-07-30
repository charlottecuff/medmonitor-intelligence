//
//  HealthProfileRepository.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 08/07/2026.
//
//  CRUD for the user's manually-entered health profile (one per user,
//  overwritten on each edit rather than kept as history).

import Foundation
import CoreData

final class HealthProfileRepository {

    private let persistenceService: PersistenceService

    init(persistenceService: PersistenceService) {
        self.persistenceService = persistenceService
    }

    // - Fetch
    func fetch(for userId: UUID) -> HealthProfile? {
        let context = persistenceService.viewContext
        let request: NSFetchRequest<HealthProfileEntity> = HealthProfileEntity.fetchRequest()
        request.predicate = NSPredicate(format: "userId == %@", userId as CVarArg)
        request.fetchLimit = 1

        guard let entity = try? context.fetch(request).first else {
            return nil
        }
        return mapToProfile(entity: entity)
    }

    // - Save
    // Overwrites any existing profile for this user (there is only ever one).
    func save(_ profile: HealthProfile) {
        let context = persistenceService.viewContext
        let request: NSFetchRequest<HealthProfileEntity> = HealthProfileEntity.fetchRequest()
        request.predicate = NSPredicate(format: "userId == %@", profile.userId as CVarArg)
        request.fetchLimit = 1
        
        // checking if user exist already
        let entity = (try? context.fetch(request).first) ?? HealthProfileEntity(context: context)

        entity.userId = profile.userId
        entity.age = profile.age
        entity.gender = profile.gender
        entity.height = profile.height
        entity.weight = profile.weight
        entity.cholesterol = profile.cholesterol
        entity.glucose = profile.glucose
        entity.smokes = profile.smokes
        entity.alcohol = profile.alcohol
        entity.manualSystolicBP = profile.manualSystolicBP
        entity.manualDiastolicBP = profile.manualDiastolicBP
        entity.updatedAt = profile.updatedAt

        persistenceService.saveContext()
    }

    // - Private Mapper
    private func mapToProfile(entity: HealthProfileEntity) -> HealthProfile {
        HealthProfile(
            userId: entity.userId ?? UUID(),
            age: entity.age,
            gender: entity.gender,
            height: entity.height,
            weight: entity.weight,
            cholesterol: entity.cholesterol,
            glucose: entity.glucose,
            smokes: entity.smokes,
            alcohol: entity.alcohol,
            manualSystolicBP: entity.manualSystolicBP,
            manualDiastolicBP: entity.manualDiastolicBP,
            updatedAt: entity.updatedAt ?? Date()
        )
    }
}
