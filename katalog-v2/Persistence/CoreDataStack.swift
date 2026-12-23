import CoreData
import Foundation

final class CoreDataStack {
    static let shared = CoreDataStack()

    let persistentContainer: NSPersistentContainer

    var viewContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }

    init(inMemory: Bool = false, managedObjectModel: NSManagedObjectModel? = nil) {
        let model: NSManagedObjectModel
        if let managedObjectModel {
            model = managedObjectModel
        } else {
            let bundle = Bundle(for: CoreDataStack.self)
            guard let modelURL = bundle.url(forResource: "KatalogModel", withExtension: "momd"),
                  let loadedModel = NSManagedObjectModel(contentsOf: modelURL) else {
                fatalError("Gagal memuat model Core Data KatalogModel.")
            }
            model = loadedModel
        }

        persistentContainer = NSPersistentContainer(
            name: "KatalogModel",
            managedObjectModel: model
        )

        if inMemory {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            persistentContainer.persistentStoreDescriptions = [description]
        }

        persistentContainer.loadPersistentStores { _, error in
            if let error {
                assertionFailure("Gagal memuat persistent store Core Data: \(error.localizedDescription)")
            }
        }

        persistentContainer.viewContext.automaticallyMergesChangesFromParent = true
        persistentContainer.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    func saveContext() {
        let context = persistentContainer.viewContext
        guard context.hasChanges else { return }

        do {
            try context.save()
        } catch {
            context.rollback()
            assertionFailure("Gagal menyimpan perubahan Core Data: \(error.localizedDescription)")
        }
    }
}
