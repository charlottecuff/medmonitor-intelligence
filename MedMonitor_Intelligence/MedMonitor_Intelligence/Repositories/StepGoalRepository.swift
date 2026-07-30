//
//  StepGoalRepository.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 10/07/2026.
//

import Foundation
import CoreData

// This repositry manages the day-by-day goal data behind the step goal feature:
// fetchToday() - (Calendar.current.startOfDay(for: Date())) = is a standard Foundation API call that takes the current moment (Date()) and returns the very start of that same calendar day — i.e., midnight (00:00:00) on today's date, in the user's current calendar/timezone.
//  safe fallbacks - (?? UUID(), ?? Date(), ?? "") for any fields that came back unexpectedly empty 

final class StepGoalRepository {
    
    private let persistenceService: PersistenceService
    
    init(persistenceService: PersistenceService) {
        self.persistenceService = persistenceService
    }
    
    // get todays step Goal or if null create
    func fetchToday(for userId: UUID) -> StepGoal? {
            let context = persistenceService.viewContext
            let startOfDay = Calendar.current.startOfDay(for: Date())

            let request: NSFetchRequest<StepGoalEntity> = StepGoalEntity.fetchRequest()
            request.predicate = NSPredicate(
                format: "userId == %@ AND date >= %@",
                userId as CVarArg,
                startOfDay as CVarArg
            )
            request.fetchLimit = 1

            guard let entity = try? context.fetch(request).first else {
                return nil
            }
            return mapToStepGoal(entity: entity)
        }
    // this is used for the streak rule and progress of the user to help implement the gameification feature of the app
    func fetchHistory(for userId: UUID, days: Int = 30) -> [StepGoal] {
            let context = persistenceService.viewContext
            let startDate = Calendar.current.date(byAdding: .day, value: -days, to: Date())!

            let request: NSFetchRequest<StepGoalEntity> = StepGoalEntity.fetchRequest()
            request.predicate = NSPredicate(
                format: "userId == %@ AND date >= %@",
                userId as CVarArg,
                startDate as CVarArg
            )
            request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]

            guard let entities = try? context.fetch(request) else {
                return []
            }
            return entities.map { mapToStepGoal(entity: $0) }
        }
    // this function saves the goal and copies a simular structure to the RiskRepositry
    func save(_ goal: StepGoal) {
        let context = persistenceService.viewContext
        let startOfDay = Calendar.current.startOfDay(for: goal.date)

        let request: NSFetchRequest<StepGoalEntity> = StepGoalEntity.fetchRequest()
        request.predicate = NSPredicate(
            format: "userId == %@ AND date >= %@",
            goal.userId as CVarArg,
            startOfDay as CVarArg
        )
        request.fetchLimit = 1

        let entity = (try? context.fetch(request).first) ?? StepGoalEntity(context: context) // this line is used to combact a tricky compile error and helps to map Core's data to swift data

        entity.id = goal.id
        entity.userId = goal.userId
        entity.date = goal.date
        entity.targetSteps = Int32(goal.targetSteps)
        entity.actualSteps = Int32(goal.actualSteps)
        entity.isAchieved = goal.isAchieved
        entity.confidence = goal.confidence
        entity.adjustmentReason = goal.adjustmentReason
        entity.achievedDate = goal.achievedDate

        persistenceService.saveContext()
    }
    
    // converting Core data to a clean swift struct
    private func mapToStepGoal(entity: StepGoalEntity) -> StepGoal {
        StepGoal(
            id: entity.id ?? UUID(),
            userId: entity.userId ?? UUID(),
            date: entity.date ?? Date(),
            targetSteps: Int(entity.targetSteps),
            actualSteps: Int(entity.actualSteps),
            isAchieved: entity.isAchieved,
            confidence: entity.confidence,
            adjustmentReason: entity.adjustmentReason ?? "",
            achievedDate: entity.achievedDate
        )
    }
}



