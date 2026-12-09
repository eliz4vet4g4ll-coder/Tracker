import CoreData

final class DataBaseStore {

    // MARK: - Singleton
    static let shared = DataBaseStore()

    private init() {}

    // MARK: - Persistent Container
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "TrackerDataBase")
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                assertionFailure("Не удалось загрузить Core Data: \(error), \(error.userInfo)")
            }
        }
        return container
    }()

    // MARK: - Stores
    lazy var trackerStore = TrackerStore(context: persistentContainer.viewContext)
    lazy var trackerCategoryStore = TrackerCategoryStore(context: persistentContainer.viewContext)
    lazy var trackerRecordStore = TrackerRecordStore(context: persistentContainer.viewContext)

    // MARK: - Saving
    func saveContext() {
        let context = persistentContainer.viewContext
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            assertionFailure("Ошибка сохранения Core Data: \(error)")
        }
    }
}
