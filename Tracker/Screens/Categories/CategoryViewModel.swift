import Foundation
import Logging

struct CategoryCellModel {
    let title: String
    let isSelected: Bool   // нужна ли галочкa
}

final class CategoryViewModel {
    var onCategoriesChanged: (() -> Void)?  //байндинг изменения
    var onCategorySelected: ((String) -> Void)? // байндинг выбора
    
    private var categories: [String] = []
    var isEmpty: Bool { categories.isEmpty }    // передаем пустой экран или нет(для фона)
    private let logger = Logger(label: "Tracker.Category")
    private var selectedCategory: String?  // \/


    // MARK: - Store
    private let trackerCategoryStore: TrackerCategoryStore

    // MARK: - Init
    init(trackerCategoryStore: TrackerCategoryStore, selectedCategory: String? = nil) {
        self.trackerCategoryStore = trackerCategoryStore
        self.selectedCategory = selectedCategory
        
        trackerCategoryStore.delegate = self    // подписка на изменения
        reloadFromStore()   // сразу грузим категории из бд
    }
    
    // MARK: - заполняем категории из бд
    private func reloadFromStore() {
        categories = trackerCategoryStore.titles
        onCategoriesChanged?()  // соо - данные изменились
    }
    
    func addCategory(title: String) {
        do {
            try trackerCategoryStore.addCategory(title: title)
        } catch {
            logger.error("Не удалось сохранить категорию: \(error)")
        }
    }
    
    func numberOfRows() -> Int {
        return categories.count
    }

    func cellModel(at index: Int) -> CategoryCellModel {
        let name = categories[index]
        return CategoryCellModel(title: name, isSelected: name == selectedCategory)
    }

    func selectCategory(at index: Int) {
        let name = categories[index]
        selectedCategory = name
        onCategorySelected?(name)
    }
}


// MARK: - TrackerCategoryStoreDelegate
// передаем стор при открытии
extension CategoryViewModel: TrackerCategoryStoreDelegate {
    func trackerCategoryStoreDidUpdate() {
        reloadFromStore()
    }
}
