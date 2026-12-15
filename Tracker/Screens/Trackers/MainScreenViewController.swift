// UI главного экрана

import UIKit

// MARK: - Constants
private enum Constants {
    static let titleFontSize: CGFloat = 34   // размер большого заголовка «Трекеры»
    static let titleTopInset: CGFloat = 44   // отступ заголовка сверху
    static let sideInset: CGFloat = 16   // отступ от краёв экрана
    static let plusButtonTopInset: CGFloat = 1   // отступ кнопки «+» сверху
    static let plusButtonLeadingInset: CGFloat = 6   // отступ кнопки «+» слева
    static let sheetCornerRadius: CGFloat = 16   // скругление экрана создания трекера
    static let searchTopSpacing: CGFloat = 7   // расстояние от заголовка до поиска
    static let searchHeight: CGFloat = 36   // высота поля поиска
    static let datePickerCornerRadius: CGFloat = 16   // скругление выбора даты
    static let datePickerTopInset: CGFloat = 5   // отступ выбора даты сверху
    static let placeholderFontSize: CGFloat = 12   // шрифт текста заглушки
    static let placeholderTextSpacing: CGFloat = 8   // расстояние от картинки до текста
    static let collectionTopSpacing: CGFloat = 60   // расстояние от заголовка до коллекции
    static let cellsPerRow: CGFloat = 2   // карточек в одном ряду
    static let cellHeight: CGFloat = 148   // высота карточки трекера
    static let cellSpacing: CGFloat = 9   // расстояние между карточками
    static let sectionTopInset: CGFloat = 12   // отступ карточек от заголовка категории
    static let sectionBottomInset: CGFloat = 16   // отступ под секцией
    static let headerHeight: CGFloat = 40   // высота заголовка категории
    static let daysInWeek = 7   // дней в неделе
    static let weekdayShift = 5   // сдвиг: в Calendar неделя с воскресенья (1), у нас с понедельника (0)
    static let filterButtonWidth: CGFloat = 114   // ширина кнопки «Фильтры»
    static let filterButtonHeight: CGFloat = 50   // высота кнопки «Фильтры»
    static let filterButtonCornerRadius: CGFloat = 16   // скругление кнопки
    static let filterButtonFontSize: CGFloat = 17   // шрифт кнопки
    static let filterButtonBottomInset: CGFloat = 16   // отступ кнопки снизу
}

final class MainScreenViewController: UIViewController{
    // MARK: - Private Properties
    private let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
    
    private var backgroundImage = UIImageView()
    private let plusButton = UIButton()
    private let treckerLabel = UILabel()
    private let textLabel = UILabel()
    
    private var categories: [TrackerCategory] = [] // все трекеры
    private var currentDate : Date
    private var visibleCategories: [TrackerCategory] = []  // категории для выбранной даты
    private var searchingText = ""
    private var completedTrackers: [TrackerRecord] = []
    private var completedTrackerIds: Set<UUID> = []   // id трекеров, выполненных в currentDate
    
    private var currentFilter: TrackerFilter = .all   // по умолчанию — «Все трекеры»
    private let datePicker = UIDatePicker()
    private let filterButton = UIButton(type: .system)
    
    
    // MARK: - Stores
    private let trackerStore: TrackerStore
    private let trackerCategoryStore: TrackerCategoryStore
    private let trackerRecordStore: TrackerRecordStore
    
    // MARK: - Analytics
    private let analytics = AnalyticsService()

    // MARK: - Initialization
    init(
        trackerStore: TrackerStore,
        trackerCategoryStore: TrackerCategoryStore,
        trackerRecordStore: TrackerRecordStore,
        currentDate: Date = Date()
    ) {
        self.trackerStore = trackerStore
        self.trackerCategoryStore = trackerCategoryStore
        self.trackerRecordStore = trackerRecordStore
        self.currentDate = currentDate
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
    
    
    // MARK: - Lifecycle (viewDidLoad)
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .ypWhite
        
        setupStar()
        setupTrackerLabel()
        setupPlusButton()
        setupStarText()
        setupSearchField()
        setupDatePicker()
        
        setupCollection()
        setupFilterButton()

        trackerStore.delegate = self    // стор будет сообщать экрану об изменениях
        trackerRecordStore.delegate = self
        reloadFromStore()   // загружаем то, что уже лежит в базе
        }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        analytics.report(event: .open, screen: .main)
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        analytics.report(event: .close, screen: .main)
    }
    
    // MARK: Layouts
    private func setupStar(){
        backgroundImage = {
            let imageView = UIImageView()
            imageView.image = UIImage(named: "star")
            imageView.translatesAutoresizingMaskIntoConstraints = false
            imageView.contentMode = .scaleAspectFit
            return imageView
        }()
        view.addSubview(backgroundImage)
        
        NSLayoutConstraint.activate([
            backgroundImage.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            backgroundImage.centerYAnchor.constraint(equalTo: view.centerYAnchor)])
    }
    
    private func setupStarText(){
        textLabel.text = NSLocalizedString("trackers.emptyState.title", comment: "Empty state text on the Trackers screen when there are no trackers")
        textLabel.textColor = .ypBlack
        textLabel.font = .systemFont(ofSize: Constants.placeholderFontSize, weight: .medium)
        
        textLabel.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(textLabel)
        
        textLabel.topAnchor.constraint(equalTo: backgroundImage.bottomAnchor, constant: Constants.placeholderTextSpacing).isActive = true
        textLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
    }
    
    private func setupTrackerLabel(){
        treckerLabel.text = NSLocalizedString("trackers.title", comment: "Large title of the Trackers screen")
        treckerLabel.textColor = .ypBlack
        treckerLabel.font = .systemFont(ofSize: Constants.titleFontSize, weight: .bold)
        
        treckerLabel.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(treckerLabel)
        
        treckerLabel.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor, constant: Constants.titleTopInset).isActive = true
        treckerLabel.leadingAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.leadingAnchor, constant: Constants.sideInset).isActive = true
    }
    
    private func setupPlusButton(){
        let plusImage = UIImage(named: "PlusBtn")?.withRenderingMode(.alwaysTemplate)
        plusButton.setImage(plusImage, for: .normal)
        plusButton.tintColor = .ypBlack   // днём тёмный, ночью белый

        plusButton.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(plusButton)
        
        plusButton.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor, constant: Constants.plusButtonTopInset).isActive = true
        plusButton.leadingAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.leadingAnchor, constant: Constants.plusButtonLeadingInset).isActive = true
        
        plusButton.addTarget(self, action: #selector(buttonTapped(_:)), for: .touchUpInside)
    }
    
    func setupSearchField(){
        let searchField = UISearchTextField()
        searchField.placeholder = NSLocalizedString("trackers.search.placeholder", comment: "Placeholder of the search bar on the Trackers screen")
        
        searchField.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(searchField)
        
        searchField.topAnchor.constraint(equalTo: treckerLabel.bottomAnchor, constant: Constants.searchTopSpacing).isActive = true
        searchField.leadingAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.leadingAnchor, constant: Constants.sideInset).isActive = true
        searchField.trailingAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.trailingAnchor, constant: -Constants.sideInset).isActive = true
        searchField.heightAnchor.constraint(equalToConstant: Constants.searchHeight).isActive = true
        
        searchField.addTarget(self, action: #selector(textDidChange), for: .editingChanged)
    }
    
    private func setupDatePicker(){
        let picker = datePicker
        picker.datePickerMode = .date
        picker.date = currentDate
        picker.preferredDatePickerStyle = .compact
        picker.backgroundColor = .ypLightGray
        picker.overrideUserInterfaceStyle = .light
        
        picker.clipsToBounds = true
        picker.layer.cornerRadius = Constants.datePickerCornerRadius
        
        picker.addTarget(self, action: #selector(datePickerChanged(_:)), for: .valueChanged)
        
        picker.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(picker)
        
        picker.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor, constant: Constants.datePickerTopInset).isActive = true
        picker.trailingAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.trailingAnchor, constant: -Constants.sideInset).isActive = true
    }
    
    // Кнопка фильтров
    private func setupFilterButton() {
        filterButton.setTitle(NSLocalizedString("filters.button", comment: "Filters button"), for: .normal)
        filterButton.setTitleColor(.white, for: .normal)
        filterButton.titleLabel?.font = .systemFont(ofSize: Constants.filterButtonFontSize)
        filterButton.backgroundColor = .ypBlue
        filterButton.layer.cornerRadius = Constants.filterButtonCornerRadius
        filterButton.addTarget(self, action: #selector(filterButtonTapped), for: .touchUpInside)

        filterButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(filterButton)

        NSLayoutConstraint.activate([
            filterButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            filterButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -Constants.filterButtonBottomInset),
            filterButton.widthAnchor.constraint(equalToConstant: Constants.filterButtonWidth),
            filterButton.heightAnchor.constraint(equalToConstant: Constants.filterButtonHeight)
        ])
    }
    
    private func setupCollection() {
        collectionView.backgroundColor = .clear
        collectionView.contentInset.bottom = Constants.filterButtonHeight + Constants.filterButtonBottomInset * 2
        collectionView.register(TrackerCell.self, forCellWithReuseIdentifier: TrackerCell.identifier)
        collectionView.register(TrackerHeaderView.self,
                                forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
                                withReuseIdentifier: TrackerHeaderView.identifier)
        collectionView.dataSource = self
        collectionView.delegate = self
        
        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: treckerLabel.bottomAnchor, constant: Constants.collectionTopSpacing),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    //MARK: - Actions
    @objc private func buttonTapped(_ sender: UIButton) {
        analytics.report(event: .click, screen: .main, item: .addTrack)
        let addTracker = AddTrackerController(trackerCategoryStore: trackerCategoryStore)
        addTracker.modalPresentationStyle = .pageSheet
        if let sheet = addTracker.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.preferredCornerRadius = Constants.sheetCornerRadius
            sheet.prefersGrabberVisible = false
        }
        addTracker.onTrackerCreated = { [weak self] category in
            self?.addTracker(from: category)
        }
        present(addTracker, animated: true)
    }
    
    @objc func textDidChange(_ searchField: UISearchTextField) {
        searchingText = searchField.text ?? ""
        updateVisibleCategories()
    }
    
    @objc func datePickerChanged(_ sender: UIDatePicker) {
        currentDate = sender.date
        updateVisibleCategories()
    }
    
    @objc private func filterButtonTapped() {
        analytics.report(event: .click, screen: .main, item: .filter)
        let filtersScreen = FiltersViewController(selectedFilter: currentFilter)
        filtersScreen.onFilterSelected = { [weak self] filter in
            self?.applyFilter(filter)
        }
        present(filtersScreen, animated: true)
    }
    
    // MARK: - Private Methods
    private func applyFilter(_ filter: TrackerFilter) {
        currentFilter = filter

        if filter == .today {
            currentDate = Date()
            datePicker.setDate(currentDate, animated: true)
        }

        updateVisibleCategories()
    }
    
    // MARK: - фильтр отображения
    private func updateVisibleCategories() {
        updateCompletedIds()

        let index = (Calendar.current.component(.weekday, from: currentDate) + Constants.weekdayShift) % Constants.daysInWeek
        guard let weekday = Weekday(rawValue: index) else { return }

        let hasTrackersForDay = categories
            .flatMap { $0.trackers }
            .contains { $0.schedule.contains(weekday) }

        visibleCategories = categories.compactMap { category in
            let trackers = category.trackers.filter { tracker in
                let isForThisDay = tracker.schedule.contains(weekday)   // фильтруем по дате
                let matchesSearch = searchingText.isEmpty   // фильтруем по поиску
                    || tracker.name.lowercased().contains(searchingText.lowercased())
                let matchesFilter = matchesCurrentFilter(tracker)   // фильтруем по фильтру
                return isForThisDay && matchesSearch && matchesFilter
            }
            return trackers.isEmpty ? nil : TrackerCategory(title: category.title, trackers: trackers)
        }

        filterButton.isHidden = !hasTrackersForDay
        collectionView.reloadData()
        updatePlaceholder(hasTrackersForDay: hasTrackersForDay)
    }

    // подходит ли трекер под выбранный фильтр
    private func matchesCurrentFilter(_ tracker: Tracker) -> Bool {
        switch currentFilter {
        case .all, .today:
            return true   // сброс — показываем все
        case .completed:
            return isCompleted(tracker)
        case .uncompleted:
            return !isCompleted(tracker)
        }
    }
    
    private func toggleTracker(_ tracker: Tracker) {
        // нельзя отмечать будущие даты
        guard Calendar.current.startOfDay(for: currentDate) <= Date() else { return }
        
        do {
            if isCompleted(tracker) {
                try trackerRecordStore.removeRecord(trackerId: tracker.id, date: currentDate)
            } else {
                try trackerRecordStore.addRecord(TrackerRecord(trackerId: tracker.id, date: currentDate))
            }
        } catch {
            print("Не удалось обновить отметку: \(error)")
        }
    }
    
    // MARK: - Удаление трекера
    // диалоговое окно
    private func showDeleteConfirmation(for tracker: Tracker) {
        let alert = UIAlertController(
            title: nil,
            message: NSLocalizedString("deleteTracker.message", comment: "Delete tracker confirmation"),
            preferredStyle: .actionSheet
        )

        let deleteAction = UIAlertAction(
            title: NSLocalizedString("contextMenu.delete", comment: "Delete button"),
            style: .destructive
        ) { [weak self] _ in
            self?.deleteTracker(tracker)
        }

        let cancelAction = UIAlertAction(
            title: NSLocalizedString("button.cancel", comment: "Cancel button"),
            style: .cancel
        )

        alert.addAction(deleteAction)
        alert.addAction(cancelAction)
        present(alert, animated: true)
    }
    
    private func deleteTracker(_ tracker: Tracker) {
        do {
            try trackerStore.deleteTracker(id: tracker.id)
        } catch {
            print("Не удалось удалить трекер: \(error)")
        }
    }

    // MARK: - Редактирование трекера
    private func editTracker(_ tracker: Tracker, categoryTitle: String) {
        let completedDays = completedTrackers.filter { $0.trackerId == tracker.id }.count

        let editScreen = AddTrackerController(
            trackerCategoryStore: trackerCategoryStore,
            trackerToEdit: tracker,
            categoryTitle: categoryTitle,
            completedDays: completedDays
        )
        editScreen.onTrackerEdited = { [weak self] tracker, categoryTitle in
            do {
                try self?.trackerStore.updateTracker(tracker, categoryTitle: categoryTitle)
            } catch {
                print("Не удалось обновить трекер: \(error)")
            }
        }
        present(editScreen, animated: true)
    }

    private func isCompleted(_ tracker: Tracker) -> Bool {
        completedTrackerIds.contains(tracker.id)
    }
    
    //MARK: - Загрушка
    // прячет и показывает заглушку
    private func updatePlaceholder(hasTrackersForDay: Bool) {
        let isEmpty = visibleCategories.isEmpty
        backgroundImage.isHidden = !isEmpty
        textLabel.isHidden = !isEmpty

        if hasTrackersForDay {
            // трекеры не проходят по фильтрам
            backgroundImage.image = UIImage(named: "nothingFound")
            textLabel.text = NSLocalizedString("trackers.search.emptyState.title", comment: "Nothing found")
        } else {
            // трекеры не созданы
            backgroundImage.image = UIImage(named: "star")
            textLabel.text = NSLocalizedString("trackers.emptyState.title", comment: "No trackers")
        }
    }
    
    private func updateCompletedIds() {
        completedTrackerIds = Set(
            completedTrackers
                .filter { Calendar.current.isDate($0.date, inSameDayAs: currentDate) }
                .map { $0.trackerId }
        )
    }
    
    private func reloadFromStore() {
        categories = trackerStore.categories   // берём категории с трекерами из CoreData (makeTracker)
        completedTrackers = trackerRecordStore.records
        updateVisibleCategories()   // фильтруем по дню, reloadData, заглушка
    }
    
    // MARK: приём нового трекера
    private func addTracker(from newCategory: TrackerCategory) {
        do {
            for tracker in newCategory.trackers {
                try trackerStore.addTracker(tracker, categoryTitle: newCategory.title)
            }
        } catch {
            print("Не удалось сохранить трекер: \(error)")
        }
    }
}


// MARK: - UICollectionViewDataSource

extension MainScreenViewController: UICollectionViewDataSource {
    
    // одна секция на каждую категорию
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return visibleCategories.count
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        return visibleCategories[section].trackers.count
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: TrackerCell.identifier,
            for: indexPath) as? TrackerCell else {
            return UICollectionViewCell()
        }
        let tracker = visibleCategories[indexPath.section].trackers[indexPath.row]
        cell.nameLabel.text = tracker.name
        cell.emojiLabel.text = tracker.emoji
        cell.baseColor = tracker.color
        cell.isDone = isCompleted(tracker)
        cell.daylyCouner = completedTrackers.filter { $0.trackerId == tracker.id }.count
        cell.onPlusTapped = { [weak self] in
            self?.analytics.report(event: .click, screen: .main, item: .track)
            self?.toggleTracker(tracker)
        }
        return cell
    }
    
    // заголовок секции = название категории
    func collectionView(_ collectionView: UICollectionView,
                        viewForSupplementaryElementOfKind kind: String,
                        at indexPath: IndexPath) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader,
              let header = collectionView.dequeueReusableSupplementaryView(
                ofKind: kind,
                withReuseIdentifier: TrackerHeaderView.identifier,
                for: indexPath) as? TrackerHeaderView else {
            return UICollectionReusableView()
        }
        header.titleLabel.text = visibleCategories[indexPath.section].title
        return header
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension MainScreenViewController: UICollectionViewDelegateFlowLayout {
    // две карточки в ряд
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.frame.width - Constants.sideInset * 2 - Constants.cellSpacing) / Constants.cellsPerRow
        return CGSize(width: width, height: Constants.cellHeight)
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: Constants.sectionTopInset, left: Constants.sideInset, bottom: Constants.sectionBottomInset, right: Constants.sideInset)
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return Constants.cellSpacing
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize(width: collectionView.frame.width, height: Constants.headerHeight)
    }
    
    // MARK: - Контекстное меню
    // что показать при долгом нажатии
    func collectionView(_ collectionView: UICollectionView, contextMenuConfigurationForItemsAt indexPaths: [IndexPath], point: CGPoint) -> UIContextMenuConfiguration? {
        guard let indexPath = indexPaths.first else { return nil }
        let tracker = visibleCategories[indexPath.section].trackers[indexPath.item]
        let categoryTitle = visibleCategories[indexPath.section].title

        return UIContextMenuConfiguration(actionProvider: { [weak self] _ in
            let editAction = UIAction(
                title: NSLocalizedString("contextMenu.edit", comment: "Edit button")
            ) { _ in
                self?.analytics.report(event: .click, screen: .main, item: .edit)
                self?.editTracker(tracker, categoryTitle: categoryTitle)
            }

            let deleteAction = UIAction(
                title: NSLocalizedString("contextMenu.delete", comment: "Delete button"),
                attributes: .destructive
            ) { _ in
                self?.analytics.report(event: .click, screen: .main, item: .delete)
                self?.showDeleteConfirmation(for: tracker)
            }

            return UIMenu(children: [editAction, deleteAction]) // собирает пункты в меню
        })
    }
    
    // подсвечиваем только цветную карточку, а не всю ячейку
    func collectionView(_ collectionView: UICollectionView, contextMenuConfiguration configuration: UIContextMenuConfiguration, highlightPreviewForItemAt indexPath: IndexPath) -> UITargetedPreview? {
        makeCardPreview(at: indexPath)
    }

    func collectionView(_ collectionView: UICollectionView, contextMenuConfiguration configuration: UIContextMenuConfiguration, dismissalPreviewForItemAt indexPath: IndexPath) -> UITargetedPreview? {
        makeCardPreview(at: indexPath)
    }

    private func makeCardPreview(at indexPath: IndexPath) -> UITargetedPreview? {
        guard let cell = collectionView.cellForItem(at: indexPath) as? TrackerCell else { return nil }

        let parameters = UIPreviewParameters()
        parameters.visiblePath = UIBezierPath(
            roundedRect: cell.cardView.bounds,
            cornerRadius: cell.cardView.layer.cornerRadius   // скругление как у карточки
        )
        return UITargetedPreview(view: cell.cardView, parameters: parameters)
    }
}

// MARK: - TrackerStoreDelegate
extension MainScreenViewController: TrackerStoreDelegate {
    func trackerStoreDidUpdate() {
        reloadFromStore()
    }
}

// MARK: - TrackerRecordStoreDelegate
extension MainScreenViewController: TrackerRecordStoreDelegate {
    func trackerRecordStoreDidUpdate() {
        reloadFromStore()
    }
}
