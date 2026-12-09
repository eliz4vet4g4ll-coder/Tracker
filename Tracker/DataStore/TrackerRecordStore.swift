import CoreData

// MARK: - TrackerRecordStoreDelegate
protocol TrackerRecordStoreDelegate: AnyObject {
    func trackerRecordStoreDidUpdate()
}

final class TrackerRecordStore: NSObject {

    // MARK: - Properties
    weak var delegate: TrackerRecordStoreDelegate?
    private let context: NSManagedObjectContext

    // MARK: - Init
    init(context: NSManagedObjectContext) {
        self.context = context
        super.init()
    }

    // MARK: - FRC
    private lazy var fetchedResultsController: NSFetchedResultsController<TrackerRecordCoreData> = {
        let fetchRequest = TrackerRecordCoreData.fetchRequest()
        fetchRequest.sortDescriptors = [
            NSSortDescriptor(key: "date", ascending: true)
        ]
        let controller = NSFetchedResultsController(
            fetchRequest: fetchRequest,
            managedObjectContext: context,
            sectionNameKeyPath: nil,
            cacheName: nil
        )
        controller.delegate = self
        try? controller.performFetch()
        return controller
    }()

    // MARK: - Данные для экрана
    var records: [TrackerRecord] {
        let objects = fetchedResultsController.fetchedObjects ?? []
        return objects.compactMap { recordCoreData in
            guard
                let trackerId = recordCoreData.tracker?.id,
                let date = recordCoreData.date
            else { return nil }
            return TrackerRecord(trackerId: trackerId, date: date)
        }
    }

    // MARK: - Отмечаем трекер выполненным
    func addRecord(_ record: TrackerRecord) throws {
        // проверяем есть ли выбранный трекер
        let trackerRequest = TrackerCoreData.fetchRequest()
        trackerRequest.predicate = NSPredicate(format: "id == %@", record.trackerId as CVarArg)
        guard let trackerCoreData = try context.fetch(trackerRequest).first else { return }

        let recordCoreData = TrackerRecordCoreData(context: context)
        recordCoreData.date = Calendar.current.startOfDay(for: record.date)
        recordCoreData.tracker = trackerCoreData
        try context.save()
    }

    // MARK: - Снимаем отметку
    func removeRecord(trackerId: UUID, date: Date) throws {
        let request = TrackerRecordCoreData.fetchRequest()
        request.predicate = NSPredicate(
            format: "tracker.id == %@ AND date == %@",  // конкретный трекер и конкретный день
            trackerId as CVarArg,
            Calendar.current.startOfDay(for: date) as NSDate    // приводим к формату в бд
        )
        let records = try context.fetch(request)
        records.forEach { context.delete($0) }  // удаление
        try context.save()
    }
}

// MARK: - NSFetchedResultsControllerDelegate
extension TrackerRecordStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        delegate?.trackerRecordStoreDidUpdate()
    }
}
