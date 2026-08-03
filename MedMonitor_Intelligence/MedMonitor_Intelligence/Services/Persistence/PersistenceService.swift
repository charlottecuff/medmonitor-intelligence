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

    // Every time the app's database "blueprint" gets loaded
    // fresh, it counts as a brand new, separate copy — even if it describes
    // exactly the same data. Normally this doesn't matter, since only one
    // copy ever exists at a time. But when several tests run at the same
    // time (which is the default for our test setup), each one loads its
    // own separate copy — and having more than one copy around at once
    // confuses the database, since it can't tell which copy "owns" the
    // data. That confusion eventually causes the app to crash when saving.
    // The fix: load the blueprint once, then have every part of the app
    // share that same single copy, instead of each part loading its own.
    // this was a bug crash that only occurs when testing:
    private static let managedObjectModel: NSManagedObjectModel = {
        guard let url = Bundle.main.url(forResource: "MedMonitor", withExtension: "momd"),
              let model = NSManagedObjectModel(contentsOf: url) else {
            fatalError("Failed to locate/load the MedMonitor Core Data model")
        }
        return model
    }()

    // The container holds the entire Core Data stack.
    // "MedMonitor" must match the name of your .xcdatamodeld file exactly.
    let container: NSPersistentContainer

    //  Init
    // inMemory: true is used in unit tests — data is never written to disk.
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "MedMonitor", managedObjectModel: Self.managedObjectModel)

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

        container.loadPersistentStores { storeDescription, error in
            if let error {
                // In production this should be handled gracefully.
                // For now a fatal error surfaces the problem immediately during development.
                fatalError("Core Data failed to load: \(error.localizedDescription)")
            }

            #if DEBUG
            if let storeURL = storeDescription.url {
                let attributes = try? FileManager.default.attributesOfItem(atPath: storeURL.path)
                let protection = attributes?[.protectionKey] as? FileProtectionType
                print("Core Data store file protection: \(String(describing: protection))")
            }
            #endif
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
