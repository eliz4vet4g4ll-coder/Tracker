import XCTest
import CoreData
import SnapshotTesting
@testable import Tracker

final class MainScreenSnapshotTests: XCTestCase {

    // фиксированная дата (1 января 2026), чтобы снимок не менялся каждый день
    private let fixedDate = Date(timeIntervalSince1970: 1_767_225_600)

    // MARK: - Тесты

    func testMainScreenLight() {
        let viewController = makeMainScreen()
        assertSnapshot(of: viewController, as: .image(traits: .init(userInterfaceStyle: .light)))
    }
    
    func testMainScreenDark() {
        let viewController = makeMainScreen()
        assertSnapshot(of: viewController, as: .image(traits: .init(userInterfaceStyle: .dark)))
    }

    // MARK: - Вспомогательные методы

    // собирает главный экран с пустой базой и фиксированной датой
    private func makeMainScreen() -> MainScreenViewController {
        let context = makeInMemoryContainer().viewContext
        return MainScreenViewController(
            trackerStore: TrackerStore(context: context),
            trackerCategoryStore: TrackerCategoryStore(context: context),
            trackerRecordStore: TrackerRecordStore(context: context),
            currentDate: fixedDate
        )
    }
    // база, которая живёт только в памяти и пустая при каждом запуске
    private func makeInMemoryContainer() -> NSPersistentContainer {
        let model = DatabaseStore.shared.persistentContainer.managedObjectModel
        let container = NSPersistentContainer(name: "TrackerDataBase", managedObjectModel: model)

        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        container.persistentStoreDescriptions = [description]

        container.loadPersistentStores { _, error in
            if let error {
                XCTFail("Не удалось создать базу в памяти: \(error)")
            }
        }
        return container
    }
}
