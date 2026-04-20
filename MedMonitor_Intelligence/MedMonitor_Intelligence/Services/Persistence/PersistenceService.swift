//
//  PersistenceService.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte  on 20/04/2026.
//
//  Owns the Core Data stack for the entire app.
//  NSFileProtectionComplete encrypts the database file using the device
//  passcode. The file is unreadable when the device is locked.
//  This is required for HIPAA-aligned data protection in a healthcare app.
//  Conforms to PersistenceServiceProtocol for testability.

import Foundation
import CoreData

//  - PersistenceService
final class PersistenceService: PersistenceServiceProtocol {

    // The container holds the entire Core Data stack.
    // "MedMonitor" must match the name of your .xcdatamodeld file exactly.
    let container: NSPersistentContainer

    //  Init
    // inMemory: true is used in unit tests — data is never written to disk.
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "MedMonitor")

        if inMemory {
            // Point the store at /dev/null so nothing is persisted.
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        } else {
            // Apply NSFileProtectionComplete so the database file is encrypted
            // at rest and only accessible while the device is unlocked.
            let description = container.persistentStoreDescriptions.first
            description?.setOption(
                FileProtectionType.complete as NSObject,
                forKey: NSPersistentStoreFileProtectionKey
            )
        }

        container.loadPersistentStores { _, error in
            if let error {
                // In production this should be handled gracefully.
                // For now a fatal error surfaces the problem immediately during development.
                fatalError("Core Data failed to load: \(error.localizedDescription)")
            }
        }

        // Automatically merge changes from background contexts into the view context.
        // This keeps the UI in sync when data is written on a background thread.
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    //  viewContext
    // Use this on the main thread for reading data to display in the UI.
    var viewContext: NSManagedObjectContext {
        container.viewContext
    }

    // newBackgroundContext
    // Use this for write operations (saves, deletes) to avoid blocking the UI thread.
    func newBackgroundContext() -> NSManagedObjectContext {
        container.newBackgroundContext()
    }

    //  saveContext
    // Persists any pending changes in the view context to disk.
    // Called after any create/update/delete operation.
    func saveContext() {
        let context = container.viewContext
        guard context.hasChanges else { return }

        do {
            try context.save()
        } catch {
            // Surface save errors immediately during development.
            fatalError("Core Data save failed: \(error.localizedDescription)")
        }
    }
}
