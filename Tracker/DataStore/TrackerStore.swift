import CoreData
import UIKit

// MARK: - изменения данных
protocol TrackerStoreDelegate: AnyObject {
    func trackerStoreDidUpdate()
}

final class TrackerStore: NSObject {
    weak var delegate: TrackerStoreDelegate?
    private let context: NSManagedObjectContext
    
    // передаем context при создании
    init(context: NSManagedObjectContext) {
        self.context = context
        super.init()
    }
    
    // MARK: - fetchedResultsController(FRC)
    private lazy var fetchedResultsController: NSFetchedResultsController<TrackerCoreData> = {
        let fetchRequest = TrackerCoreData.fetchRequest()  // запрос к бд
        
        // сортировка
        fetchRequest.sortDescriptors = [
            NSSortDescriptor(key: "trackerCategory.title", ascending: true),  // по названию категории
            NSSortDescriptor(key: "name", ascending: true)  // по имени
        ]
        
        let controller = NSFetchedResultsController(
            fetchRequest: fetchRequest,
            managedObjectContext: context,
            sectionNameKeyPath: "trackerCategory.title",  // категории по секциям
            cacheName: nil
        )
        controller.delegate = self  // FRC сообщает стору об изменениях
        try? controller.performFetch()  // загрузка из бд
        return controller
    }()
    
    
    // MARK: - Данные для экрана
    var categories: [TrackerCategory] {
        let sections = fetchedResultsController.sections ?? []
        return sections.map { section in
            let objects = section.objects as? [TrackerCoreData] ?? []   // трекеры из категории
            let trackers = objects.compactMap { makeTracker(from: $0) }
            return TrackerCategory(title: section.name, trackers: trackers)
        }
    }
    
    
    // MARK: - Добавляем трекер из UI в бд
    func addTracker(_ tracker: Tracker, categoryTitle: String) throws {
        let category = try fetchOrCreateCategory(title: categoryTitle)

        // переносим в бд
        let trackerCoreData = TrackerCoreData(context: context)
        trackerCoreData.id = tracker.id
        trackerCoreData.name = tracker.name
        trackerCoreData.emoji = tracker.emoji
        trackerCoreData.color = tracker.color.hexString
        trackerCoreData.schedule = tracker.schedule
            .map { String($0.rawValue) }
            .joined(separator: ",")
    
        // заносим в нужную категорию
        trackerCoreData.trackerCategory = category

        try context.save()  // сохраняем черновик
    }
    
    
    // MARK: - Переводим трекер из бд в UI
    private func makeTracker(from trackerCoreData: TrackerCoreData) -> Tracker? {
        // просверка, что все поля есть
        guard
            let id = trackerCoreData.id,
            let name = trackerCoreData.name,
            let emoji = trackerCoreData.emoji,
            let colorHex = trackerCoreData.color,
            let color = UIColor(hex: colorHex)
        else { return nil }
        
        // переводим цифры в дни неделеи
        let schedule = (trackerCoreData.schedule ?? "")
            .split(separator: ",")
            .compactMap { Int($0) }
            .compactMap { Weekday(rawValue: $0) }
        
        // возвращаем трекер для UI
        return Tracker(
            id: id,
            name: name,
            color: color,
            emoji: emoji,
            schedule: Set(schedule))
    }
    
    //MARK: - Находим/создаем категорию
    // для нового трекера
    private func fetchOrCreateCategory(title: String) throws -> TrackerCategoryCoreData {
        let request = TrackerCategoryCoreData.fetchRequest()
        request.predicate = NSPredicate(format: "title == %@", title)   // фильтр запроса по категории

        if let existing = try context.fetch(request).first {
            return existing
        }

        let category = TrackerCategoryCoreData(context: context)
        category.title = title
        return category
    }
    
    // MARK: - Удаляем трекер из бд
    func deleteTracker(id: UUID) throws {
        let request = TrackerCoreData.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)   // ищем трекер по id
        
        let trackers = try context.fetch(request)
        trackers.forEach { context.delete($0) }   // помечаем на удаление
        try context.save()
    }
    
    // MARK: - Обновляем трекер в бд
    func updateTracker(_ tracker: Tracker, categoryTitle: String) throws {
        let request = TrackerCoreData.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", tracker.id as CVarArg)   // ищем по id
        guard let trackerCoreData = try context.fetch(request).first else { return }

        trackerCoreData.name = tracker.name
        trackerCoreData.emoji = tracker.emoji
        trackerCoreData.color = tracker.color.hexString
        trackerCoreData.schedule = tracker.schedule
            .map { String($0.rawValue) }
            .joined(separator: ",")
        trackerCoreData.trackerCategory = try fetchOrCreateCategory(title: categoryTitle)

        try context.save()
    }

}


// MARK: - NSFetchedResultsControllerDelegate
extension TrackerStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        delegate?.trackerStoreDidUpdate()
    }
}
