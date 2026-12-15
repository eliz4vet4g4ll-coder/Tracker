import UIKit

final class AddTrackerController: UIViewController {
    var onTrackerCreated: ((TrackerCategory) -> Void)?

    @objc private func createTapped() {
        guard let categoryTitle = selectedCategory,
              let emojiIndex = selectedEmojiIndex,
              let colorIndex = selectedColorIndex else { return }

        let tracker = Tracker(name: trackerName,
                              color: TrackerFormData.colors[colorIndex],
                              emoji: TrackerFormData.emojis[emojiIndex],
                              schedule: selectedDays)
        let category = TrackerCategory(title: categoryTitle, trackers: [tracker])

        onTrackerCreated?(category)
        dismiss(animated: true)
    }

    private var selectedCategory: String?
    private var selectedDays = Set<Weekday>()
    private var selectedEmojiIndex: Int?
    private var selectedColorIndex: Int?

    private let trackerCategoryStore: TrackerCategoryStore

    init(trackerCategoryStore: TrackerCategoryStore) {
        self.trackerCategoryStore = trackerCategoryStore
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    private var scheduleText: String? {
        if selectedDays.isEmpty { return nil }
        if selectedDays.count == Weekday.allCases.count { return NSLocalizedString("schedule.everyDay", comment: "Schedule subtitle when all weekdays are selected") }
        return Weekday.allCases
            .filter { selectedDays.contains($0) }
            .map { $0.shortTitle }
            .joined(separator: ", ")
    }
    private let titleLabel = UITextField()
    private let cancelButton = UIButton(type: .system)
    private let createButton = UIButton(type: .system)
    private let stackView = UIStackView()

    private let collectionView = UICollectionView(frame: .zero,
                                                  collectionViewLayout: UICollectionViewFlowLayout())

    private let options = [
        NSLocalizedString("newHabit.option.category", comment: "Title of the Category option on the New habit screen"),
        NSLocalizedString("newHabit.option.schedule", comment: "Title of the Schedule option on the New habit screen")
    ]
    private var trackerName = ""

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .ypWhite
        
        setupTitle()
        setupButtons()
        setupCollection()
    }

    // MARK: - Настройка элементов

    private func setupTitle() {
        titleLabel.text = NSLocalizedString("newHabit.title", comment: "Title of the New habit screen")
        titleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: 27),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    private func setupButtons() {
        cancelButton.setTitle(NSLocalizedString("button.cancel", comment: "Title of the Cancel button"), for: .normal)
        cancelButton.setTitleColor(.ypRed, for: .normal)
        cancelButton.layer.borderWidth = 1
        cancelButton.layer.borderColor = UIColor.ypRed.cgColor
        cancelButton.layer.cornerRadius = 16
        cancelButton.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)

        createButton.setTitle(NSLocalizedString("button.create", comment: "Title of the Create button on the New habit screen"), for: .normal)
        createButton.setTitleColor(.ypWhite, for: .normal)
        createButton.backgroundColor = .ypGray
        createButton.layer.cornerRadius = 16
        createButton.isEnabled = false
        createButton.addTarget(self, action: #selector(createTapped), for: .touchUpInside)

        stackView.axis = .horizontal
        stackView.spacing = 8
        stackView.distribution = .fillEqually
        stackView.addArrangedSubview(cancelButton)
        stackView.addArrangedSubview(createButton)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            stackView.heightAnchor.constraint(equalToConstant: 60)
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
            collectionView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 38),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: stackView.topAnchor, constant: -16)
        ])
    }

    // MARK: - Действия

    @objc private func cancelTapped() {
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
}

// MARK: - UICollectionViewDataSource

extension AddTrackerController: UICollectionViewDataSource {

    // 0 — название, 1 — категория/расписание, 2 — эмодзи, 3 — цвет
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 4
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        switch section {
        case 0: return 1
        case 1: return options.count
        case 2: return TrackerFormData.emojis.count
        case 3: return TrackerFormData.colors.count
        default: return 0
        }
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.section == 0 {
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

        if indexPath.section == 2 {
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: EmojiCell.identifier,
                for: indexPath) as? EmojiCell else {
                return UICollectionViewCell()
            }
            cell.configure(emoji: TrackerFormData.emojis[indexPath.item],
                           isSelected: indexPath.item == selectedEmojiIndex)
            return cell
        }

        if indexPath.section == 3 {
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
            subtitle: indexPath.row == 0 ? selectedCategory : scheduleText,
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
        header.configure(title: indexPath.section == 2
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
        if indexPath.section >= 2 {
            let side = floor((collectionView.frame.width - 18 * 2) / 6)
            return CGSize(width: side, height: side)
        }
        return CGSize(width: collectionView.frame.width - 32, height: 75)
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        if section >= 2 {
            return UIEdgeInsets(top: 24, left: 18, bottom: 16, right: 18)
        }
        return UIEdgeInsets(top: 0, left: 16, bottom: 24, right: 16)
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
        return section >= 2
            ? CGSize(width: collectionView.frame.width, height: 18)
            : .zero
    }

    // действия при нажатии
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)

        switch indexPath.section {
        case 1:
            openOption(at: indexPath.row)
        case 2:
            let previousIndex = selectedEmojiIndex
            selectedEmojiIndex = indexPath.item
            refreshSelection(in: collectionView, at: indexPath, previousIndex: previousIndex)
            updateCreateButtonState()
        case 3:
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
        case 0:
            // передаём стор при открытии экрана
            let vc = CategoryViewController(trackerCategoryStore: trackerCategoryStore, selectedCategory: selectedCategory) // галочка при повторном открытии 
            vc.onCategorySelected = { [weak self] name in
                self?.selectedCategory = name
                self?.collectionView.reloadData()
                self?.updateCreateButtonState()
            }
            present(vc, animated: true)
        case 1:
            let vc = ScheduleViewController()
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
