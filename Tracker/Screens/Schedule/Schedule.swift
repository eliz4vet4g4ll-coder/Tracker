import UIKit

// MARK: - Constants
private enum Constants {
    static let titleFontSize: CGFloat = 16   // размер шрифта заголовка
    static let titleTopInset: CGFloat = 27   // отступ заголовка сверху
    static let buttonCornerRadius: CGFloat = 16   // скругление кнопки
    static let buttonHeight: CGFloat = 60   // высота кнопки
    static let buttonSideInset: CGFloat = 20   // отступ кнопки от краёв
    static let bottomInset: CGFloat = 16   // отступ снизу (кнопка и таблица)
    static let rowHeight: CGFloat = 75   // высота строки таблицы
    static let sideInset: CGFloat = 16   // отступ таблицы и разделителей от краёв
    static let tableTopSpacing: CGFloat = 38   // расстояние от заголовка до таблицы
}


final class ScheduleViewController: UIViewController {
    
    // Сюда вернём выбранные дни (0 = Понедельник ... 6 = Воскресенье)
    var onDone: ((Set<Weekday>) -> Void)?
    
    private let days = Weekday.allCases

    var selectedDays = Set<Weekday>()
    
    private let titleLabel = UILabel()
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let doneButton = UIButton(type: .system)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .ypWhite
        
        setupTitle()
        setupDoneButton()
        setupTableView()
    }
    
    private func setupTitle() {
        titleLabel.text = NSLocalizedString("schedule.title", comment: "Title of the Schedule screen")
        titleLabel.font = .systemFont(ofSize: Constants.titleFontSize, weight: .medium)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: Constants.titleTopInset),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    private func setupDoneButton() {
        doneButton.setTitle(NSLocalizedString("button.done", comment: "Title of the Done button"), for: .normal)
        doneButton.setTitleColor(.ypWhite, for: .normal)
        doneButton.backgroundColor = .ypBlack
        doneButton.layer.cornerRadius = Constants.buttonCornerRadius
        doneButton.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)
        doneButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(doneButton)
        
        NSLayoutConstraint.activate([
            doneButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.buttonSideInset),
            doneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Constants.buttonSideInset),
            doneButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -Constants.bottomInset),
            doneButton.heightAnchor.constraint(equalToConstant: Constants.buttonHeight)
        ])
    }
    
    private func setupTableView() {
        tableView.backgroundColor = .clear
        tableView.rowHeight = Constants.rowHeight
        tableView.separatorInset = UIEdgeInsets(top: 0, left: Constants.sideInset, bottom: 0, right: Constants.sideInset)
        tableView.register(ScheduleCell.self, forCellReuseIdentifier: ScheduleCell.identifier)
        tableView.dataSource = self
        
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: Constants.tableTopSpacing),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.sideInset),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Constants.sideInset),
            tableView.bottomAnchor.constraint(equalTo: doneButton.topAnchor, constant: -Constants.bottomInset)
        ])
    }
    
    @objc private func doneTapped() {
        onDone?(selectedDays)
        dismiss(animated: true)
    }
    
    @objc private func switchChanged(_ sender: UISwitch) {
        let day = days[sender.tag]
        if sender.isOn {
            selectedDays.insert(day)
        } else {
            selectedDays.remove(day)
        }
    }
}

// MARK: - UITableViewDataSource

extension ScheduleViewController: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return days.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: ScheduleCell.identifier,
            for: indexPath) as? ScheduleCell else {
            return UITableViewCell()
        }
        
        let day = days[indexPath.row]
        cell.titleLabel.text = day.title
        cell.daySwitch.tag = indexPath.row
        cell.daySwitch.isOn = selectedDays.contains(day)
        
        // ГЛАВНОЕ: подписываемся на переключение
        cell.daySwitch.removeTarget(nil, action: nil, for: .valueChanged)
        cell.daySwitch.addTarget(self, action: #selector(switchChanged(_:)), for: .valueChanged)
        
        let isFirst = indexPath.row == 0
        let isLast = indexPath.row == days.count - 1
        
        var corners: CACornerMask = []
        if isFirst { corners.formUnion([.layerMinXMinYCorner, .layerMaxXMinYCorner]) }
        if isLast { corners.formUnion([.layerMinXMaxYCorner, .layerMaxXMaxYCorner]) }
        cell.layer.maskedCorners = corners
        
        cell.separatorInset = isLast
            ? UIEdgeInsets(top: 0, left: 0, bottom: 0, right: .greatestFiniteMagnitude)
            : UIEdgeInsets(top: 0, left: Constants.sideInset, bottom: 0, right: Constants.sideInset)
        
        return cell
    }
}
