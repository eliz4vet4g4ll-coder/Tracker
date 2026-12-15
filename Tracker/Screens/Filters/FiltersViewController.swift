import UIKit

// MARK: - Constants
private enum Constants {
    static let titleFontSize: CGFloat = 16   // размер шрифта заголовка
    static let titleTopInset: CGFloat = 27   // отступ заголовка сверху
    static let tableTopSpacing: CGFloat = 38   // от заголовка до таблицы
    static let sideInset: CGFloat = 16   // отступ таблицы от краёв
    static let rowHeight: CGFloat = 75   // высота строки
    static let cornerRadius: CGFloat = 16   // скругление таблицы
}

final class FiltersViewController: UIViewController {
    // MARK: - Public Properties
    var onFilterSelected: ((TrackerFilter) -> Void)?

    // MARK: - Private Properties
    private let filters = TrackerFilter.allCases
    private let selectedFilter: TrackerFilter

    private let titleLabel = UILabel()
    private let tableView = UITableView()

    // MARK: - Initialization
    init(selectedFilter: TrackerFilter) {
        self.selectedFilter = selectedFilter
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .ypWhite

        setupTitle()
        setupTableView()
    }

    // MARK: - Layout
    private func setupTitle() {
        titleLabel.text = NSLocalizedString("filters.title", comment: "Title of the Filters screen")
        titleLabel.font = .systemFont(ofSize: Constants.titleFontSize, weight: .medium)
        titleLabel.textColor = .ypBlack
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: Constants.titleTopInset),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    private func setupTableView() {
        tableView.backgroundColor = .clear
        tableView.rowHeight = Constants.rowHeight
        tableView.isScrollEnabled = false   // отключаем прокрутку
        tableView.separatorInset = UIEdgeInsets(top: 0, left: Constants.sideInset, bottom: 0, right: Constants.sideInset)
        tableView.layer.cornerRadius = Constants.cornerRadius
        tableView.layer.masksToBounds = true
        tableView.register(CategoryCell.self, forCellReuseIdentifier: CategoryCell.reuseIdentifier)
        tableView.dataSource = self
        tableView.delegate = self

        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: Constants.tableTopSpacing),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.sideInset),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Constants.sideInset),
            tableView.heightAnchor.constraint(equalToConstant: Constants.rowHeight * CGFloat(filters.count))
        ])
    }
}

// MARK: - UITableViewDataSource
extension FiltersViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        filters.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: CategoryCell.reuseIdentifier, for: indexPath
        ) as? CategoryCell else {
            return UITableViewCell()
        }

        let filter = filters[indexPath.row]
        let showsCheckmark = filter == selectedFilter && filter.isActive
        cell.configure(with: CategoryCellModel(title: filter.title, isSelected: showsCheckmark))

        let isLast = indexPath.row == filters.count - 1
        cell.separatorInset = isLast
            ? UIEdgeInsets(top: 0, left: 0, bottom: 0, right: .greatestFiniteMagnitude)
            : UIEdgeInsets(top: 0, left: Constants.sideInset, bottom: 0, right: Constants.sideInset)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension FiltersViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        onFilterSelected?(filters[indexPath.row])
        dismiss(animated: true)
    }
}
