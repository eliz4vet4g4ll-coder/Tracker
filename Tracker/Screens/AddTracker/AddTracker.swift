import UIKit

// MARK: - Constants
private enum Constants {
    static let titleFontSize: CGFloat = 16   // размер шрифта заголовка
    static let titleTopInset: CGFloat = 27   // отступ заголовка сверху
    static let buttonCornerRadius: CGFloat = 16   // скругление кнопок
    static let cancelBorderWidth: CGFloat = 1   // толщина рамки кнопки «Отменить»
    static let buttonsSpacing: CGFloat = 8   // расстояние между кнопками
    static let buttonHeight: CGFloat = 60   // высота кнопок
    static let buttonSideInset: CGFloat = 20   // отступ кнопок от краёв
    static let bottomInset: CGFloat = 16   // отступ кнопок снизу и коллекции от кнопок
    static let collectionTopSpacing: CGFloat = 38   // расстояние от заголовка до коллекции
    static let sideInset: CGFloat = 16   // отступ поля и опций от краёв
    static let rowHeight: CGFloat = 75   // высота поля и строк опций
    static let optionsBottomInset: CGFloat = 24   // отступ под полем и опциями
    static let gridItemsPerRow: CGFloat = 6   // эмодзи и цветов в одном ряду
    static let gridSideInset: CGFloat = 18   // отступ сетки эмодзи и цветов от краёв
    static let gridTopInset: CGFloat = 24   // отступ сетки от заголовка секции
    static let gridBottomInset: CGFloat = 16   // отступ под сеткой
    static let headerHeight: CGFloat = 18   // высота заголовков «Emoji» и «Цвет»
    static let daysLabelFontSize: CGFloat = 32   // шрифт счётчика дней
    static let daysLabelBottomSpacing: CGFloat = 40   // от счётчика дней до поля названия
}

// номера секций коллекции
private enum Section {
    static let name = 0       // поле названия
    static let options = 1    // категория и расписание
    static let emoji = 2      // эмодзи
    static let color = 3      // цвета
    static let count = 4      // всего секций
}

// номера строк в секции опций
private enum OptionRow {
    static let category = 0
    static let schedule = 1
}

final class AddTrackerController: UIViewController {
    var onTrackerCreated: ((TrackerCategory) -> Void)?
    var onTrackerEdited: ((Tracker, String) -> Void)?
    
    // MARK: - Private Properties
    private let trackerCategoryStore: TrackerCategoryStore

    private var selectedCategory: String?
    private var selectedDays = Set<Weekday>()
    private var selectedEmojiIndex: Int?
    private var selectedColorIndex: Int?
    
    private var trackerName = ""
    private let trackerToEdit: Tracker?
    private let completedDays: Int
    private var isEditMode: Bool { trackerToEdit != nil }
    
    private let daysLabel = UILabel()
    private let titleLabel = UITextField()
    private let cancelButton = UIButton(type: .system)
    private let createButton = UIButton(type: .system)
    private let stackView = UIStackView()
    private let collectionView = UICollectionView(frame: .zero, collectionViewLayout: UICollectionViewFlowLayout())
    
    private var scheduleText: String? {
        if selectedDays.isEmpty { return nil }
        if selectedDays.count == Weekday.allCases.count { return NSLocalizedString("schedule.everyDay", comment: "Schedule subtitle when all weekdays are selected") }
        return Weekday.allCases
            .filter { selectedDays.contains($0) }
            .map { $0.shortTitle }
            .joined(separator: ", ")
    }

    private let options = [
        NSLocalizedString("newHabit.option.category", comment: "Title of the Category option on the New habit screen"),
        NSLocalizedString("newHabit.option.schedule", comment: "Title of the Schedule option on the New habit screen")
    ]

    
    // MARK: - Initialization
    init(trackerCategoryStore: TrackerCategoryStore,
         trackerToEdit: Tracker? = nil,
         categoryTitle: String? = nil,
         completedDays: Int = 0) {
        self.trackerCategoryStore = trackerCategoryStore
        self.trackerToEdit = trackerToEdit
        self.completedDays = completedDays
        super.init(nibName: nil, bundle: nil)

        // при редактировании
        if let tracker = trackerToEdit {
            trackerName = tracker.name
            selectedCategory = categoryTitle
            selectedDays = tracker.schedule
            selectedEmojiIndex = TrackerFormData.emojis.firstIndex(of: tracker.emoji)
            selectedColorIndex = TrackerFormData.colors.firstIndex { $0.hexString == tracker.color.hexString }
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Lifecycle (viewDidLoad)
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .ypWhite
        
        setupTitle()
        setupDaysLabel()
        setupButtons()
        setupCollection()
        updateCreateButtonState()
    }

    // MARK: - Настройка элементов
    private func setupTitle() {
        titleLabel.text = isEditMode
        ? NSLocalizedString("editHabit.title", comment: "Title of the Edit habit screen")
        : NSLocalizedString("newHabit.title", comment: "Title of the New habit screen")
        titleLabel.font = .systemFont(ofSize: Constants.titleFontSize, weight: .medium)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: Constants.titleTopInset),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    private func setupButtons() {
        cancelButton.setTitle(NSLocalizedString("button.cancel", comment: "Title of the Cancel button"), for: .normal)
        cancelButton.setTitleColor(.ypRed, for: .normal)
        cancelButton.layer.borderWidth = Constants.cancelBorderWidth
        cancelButton.layer.borderColor = UIColor.ypRed.cgColor
        cancelButton.layer.cornerRadius = Constants.buttonCornerRadius
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)

        let buttonTitle = isEditMode
        ? NSLocalizedString("button.save", comment: "Save button")
        : NSLocalizedString("button.create", comment: "Create button")
        createButton.setTitle(buttonTitle, for: .normal)
        createButton.setTitleColor(.ypWhite, for: .normal)
        createButton.backgroundColor = .ypGray
        createButton.layer.cornerRadius = Constants.buttonCornerRadius
        createButton.isEnabled = false
        createButton.addTarget(self, action: #selector(createTapped), for: .touchUpInside)

        stackView.axis = .horizontal
        stackView.spacing = Constants.buttonsSpacing
        stackView.distribution = .fillEqually
        stackView.addArrangedSubview(cancelButton)
        stackView.addArrangedSubview(createButton)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.buttonSideInset),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Constants.buttonSideInset),
            stackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -Constants.bottomInset),
            stackView.heightAnchor.constraint(equalToConstant: Constants.buttonHeight)
        ])
    }
    
    private func setupCollection() {
        collectionView.backgroundColor = .clear
        collectionView.keyboardDismissMode = .onDrag
        collectionView.alwaysBounceVertical = true
        collectionView.register(TextFieldCell.self, forCellWithReuseIdentifier: TextFieldCell.identifier)
        collectionView.register(TrackerFormOptionCell.self, forCellWithReuseIdentifier: TrackerFormOptionCell.identifier)
        collectionView.register(EmojiCell.self, forCellWithReuseIdentifier: EmojiCell.identifier)
        collectionView.register(ColorCell.self, forCellWithReuseIdentifier: ColorCell.identifier)
        collectionView.register(
            TrackerFormHeaderView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: TrackerFormHeaderView.identifier
        )
        collectionView.dataSource = self
        collectionView.delegate = self

        collectionView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            isEditMode
                ? collectionView.topAnchor.constraint(equalTo: daysLabel.bottomAnchor, constant: Constants.daysLabelBottomSpacing)
                : collectionView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: Constants.collectionTopSpacing),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: stackView.topAnchor, constant: -Constants.bottomInset)
        ])
    }

    // MARK: - Actions
    @objc private func cancelTapped() {
        dismiss(animated: true)
    }
    
    @objc private func createTapped() {
        guard let categoryTitle = selectedCategory,
              let emojiIndex = selectedEmojiIndex,
              let colorIndex = selectedColorIndex else { return }

        let tracker = Tracker(id: trackerToEdit?.id ?? UUID(),   // при редактировании id остаётся прежним
                              name: trackerName,
                              color: TrackerFormData.colors[colorIndex],
                              emoji: TrackerFormData.emojis[emojiIndex],
                              schedule: selectedDays)

        if isEditMode {
            onTrackerEdited?(tracker, categoryTitle)
        } else {
            onTrackerCreated?(TrackerCategory(title: categoryTitle, trackers: [tracker]))
        }
        dismiss(animated: true)
    }

    private func nameChanged(_ text: String) {
        trackerName = text
        updateCreateButtonState()
    }

    // включает кнопку «Создать», только когда заполнено всё
    private func updateCreateButtonState() {
        let isFilled = !trackerName.isEmpty
            && selectedCategory != nil
            && !selectedDays.isEmpty
            && selectedEmojiIndex != nil
            && selectedColorIndex != nil
        createButton.isEnabled = isFilled
        createButton.backgroundColor = isFilled ? .ypBlack : .ypGray
    }
    
    //  Счётчик дней для EditMode
    private func setupDaysLabel() {
        guard isEditMode else { return }
        
        daysLabel.text = String.localizedStringWithFormat(
            NSLocalizedString("numberOfDays", comment: "Number of checked days"),
            completedDays
        )
        daysLabel.font = .systemFont(ofSize: Constants.daysLabelFontSize, weight: .bold)
        daysLabel.textColor = .ypBlack
        daysLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(daysLabel)

        NSLayoutConstraint.activate([
            daysLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: Constants.collectionTopSpacing),
            daysLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
}


// MARK: - UICollectionViewDataSource
extension AddTrackerController: UICollectionViewDataSource {

    // 0 — название, 1 — категория/расписание, 2 — эмодзи, 3 — цвет
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return Section.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        switch section {
        case Section.name: return 1
        case Section.options: return options.count
        case Section.emoji: return TrackerFormData.emojis.count
        case Section.color: return TrackerFormData.colors.count
        default: return 0
        }
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.section == Section.name {
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: TextFieldCell.identifier,
                for: indexPath) as? TextFieldCell else {
                return UICollectionViewCell()
            }
            cell.configure(text: trackerName)
            cell.onTextChanged = { [weak self] text in
                self?.nameChanged(text)
            }
            return cell
        }

        if indexPath.section == Section.emoji {
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: EmojiCell.identifier,
                for: indexPath) as? EmojiCell else {
                return UICollectionViewCell()
            }
            cell.configure(emoji: TrackerFormData.emojis[indexPath.item],
                           isSelected: indexPath.item == selectedEmojiIndex)
            return cell
        }

        if indexPath.section == Section.color {
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: ColorCell.identifier,
                for: indexPath) as? ColorCell else {
                return UICollectionViewCell()
            }
            cell.configure(color: TrackerFormData.colors[indexPath.item],
                           isSelected: indexPath.item == selectedColorIndex)
            return cell
        }

        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: TrackerFormOptionCell.identifier,
            for: indexPath) as? TrackerFormOptionCell else {
            return UICollectionViewCell()
        }

        cell.configure(
            title: options[indexPath.row],
            subtitle: indexPath.row == OptionRow.category ? selectedCategory : scheduleText,
            isLast: indexPath.row == options.count - 1
        )

        return cell
    }

    // заголовки «Emoji» и «Цвет»
    func collectionView(_ collectionView: UICollectionView,
                        viewForSupplementaryElementOfKind kind: String,
                        at indexPath: IndexPath) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader,
              let header = collectionView.dequeueReusableSupplementaryView(
                ofKind: kind,
                withReuseIdentifier: TrackerFormHeaderView.identifier,
                for: indexPath) as? TrackerFormHeaderView else {
            return UICollectionReusableView()
        }
        header.configure(title: indexPath.section == Section.emoji
            ? NSLocalizedString("newHabit.section.emoji", comment: "Header of the emoji section on the New habit screen")
            : NSLocalizedString("newHabit.section.color", comment: "Header of the color section on the New habit screen"))
        return header
    }
}


// MARK: - UICollectionViewDelegateFlowLayout
extension AddTrackerController: UICollectionViewDelegateFlowLayout {

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        // эмодзи и цвета — квадратики по 6 в ряд
        if indexPath.section >= Section.emoji {
            let side = floor((collectionView.frame.width - Constants.gridSideInset * 2) / Constants.gridItemsPerRow)
            return CGSize(width: side, height: side)
        }
        return CGSize(width: collectionView.frame.width - Constants.sideInset * 2, height: Constants.rowHeight)
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        if section >= Section.emoji {
            return UIEdgeInsets(top: Constants.gridTopInset, left: Constants.gridSideInset, bottom: Constants.gridBottomInset, right: Constants.gridSideInset)
        }
        return UIEdgeInsets(top: 0, left: Constants.sideInset, bottom: Constants.optionsBottomInset, right: Constants.sideInset)
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }

    // заголовок есть только у секций «Emoji» и «Цвет»
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        referenceSizeForHeaderInSection section: Int) -> CGSize {
        return section >= Section.emoji
            ? CGSize(width: collectionView.frame.width, height: Constants.headerHeight)
            : .zero
    }

    // действия при нажатии
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)

        switch indexPath.section {
        case Section.options:
            openOption(at: indexPath.row)
        case Section.emoji:
            let previousIndex = selectedEmojiIndex
            selectedEmojiIndex = indexPath.item
            refreshSelection(in: collectionView, at: indexPath, previousIndex: previousIndex)
            updateCreateButtonState()
        case Section.color:
            let previousIndex = selectedColorIndex
            selectedColorIndex = indexPath.item
            refreshSelection(in: collectionView, at: indexPath, previousIndex: previousIndex)
            updateCreateButtonState()
        default:
            break
        }
    }

    // обновляет только две ячейки: ту, с которой сняли выделение, и новую выбранную
    private func refreshSelection(
        in collectionView: UICollectionView,
        at indexPath: IndexPath,
        previousIndex: Int?
    ) {
        guard previousIndex != indexPath.item else { return }

        var changedItems = [indexPath]
        if let previousIndex {
            changedItems.append(IndexPath(item: previousIndex, section: indexPath.section))
        }

        UIView.performWithoutAnimation {
            collectionView.reconfigureItems(at: changedItems)
        }
    }

    // открывает экран категории или расписания
    private func openOption(at row: Int) {
        switch row {
        case OptionRow.category:
            // передаём стор при открытии экрана
            let vc = CategoryViewController(trackerCategoryStore: trackerCategoryStore, selectedCategory: selectedCategory) // галочка при повторном открытии 
            vc.onCategorySelected = { [weak self] name in
                self?.selectedCategory = name
                self?.collectionView.reloadData()
                self?.updateCreateButtonState()
            }
            present(vc, animated: true)
        case OptionRow.schedule:
            let vc = ScheduleViewController()
            vc.selectedDays = selectedDays
            vc.onDone = { [weak self] days in
                self?.selectedDays = days
                self?.collectionView.reloadData()
                self?.updateCreateButtonState()
            }
            present(vc, animated: true)
        default:
            break
        }
    }
}
