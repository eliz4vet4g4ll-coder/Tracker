import UIKit

// MARK: - Constants
private enum Constants {
    static let titleFontSize: CGFloat = 16   // размер шрифта заголовка
    static let titleTopInset: CGFloat = 13   // отступ заголовка сверху
    static let buttonCornerRadius: CGFloat = 16   // скругление кнопки
    static let buttonHeight: CGFloat = 60   // высота кнопки
    static let buttonSideInset: CGFloat = 20   // отступ кнопки от краёв
    static let buttonBottomInset: CGFloat = 20   // отступ кнопки снизу
    static let sheetCornerRadius: CGFloat = 16   // скругление открываемого экрана
    static let placeholderTopSpacing: CGFloat = 232   // расстояние от заголовка до звезды
    static let placeholderFontSize: CGFloat = 12   // шрифт текста под звездой
    static let placeholderTextSpacing: CGFloat = 8   // расстояние от звезды до текста
    static let rowHeight: CGFloat = 75   // высота строки таблицы
    static let tableTopSpacing: CGFloat = 38   // расстояние от заголовка до таблицы
    static let sideInset: CGFloat = 16   // отступ таблицы от краёв
    static let tableBottomSpacing: CGFloat = 16   // расстояние от таблицы до кнопки
}

final class CategoryViewController: UIViewController{
    var onCategorySelected: ((String) -> Void)?
    private let viewModel: CategoryViewModel    // подключаем подель
    
    let textLabel = UILabel()
    let addCategoryButton = UIButton()
    var star = UIImageView()
    var centerText = UILabel()
    let tableView = UITableView()

    // MARK: - Init
    init(trackerCategoryStore: TrackerCategoryStore, selectedCategory: String? = nil) {
        self.viewModel = CategoryViewModel(trackerCategoryStore: trackerCategoryStore, selectedCategory: selectedCategory)
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
    
    // MARK: - Layouts
    func setupTextLabel(){
        textLabel.text = NSLocalizedString("category.title", comment: "Title of the Category screen")
        textLabel.font = .systemFont(ofSize: Constants.titleFontSize, weight: .medium)
        textLabel.textColor = .label
        textLabel.numberOfLines = 0
        
        textLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(textLabel)
        
        textLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: Constants.titleTopInset).isActive = true
        textLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
    }
    
    func setupAddCategoryButton(){
        addCategoryButton.setTitle(NSLocalizedString("category.addButton", comment: "Title of the Add category button"), for: .normal)
        addCategoryButton.setTitleColor(.ypWhite, for: .normal)
        addCategoryButton.backgroundColor = .ypBlack
        addCategoryButton.layer.cornerRadius = Constants.buttonCornerRadius
        
        addCategoryButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(addCategoryButton)
        
        NSLayoutConstraint.activate([
            addCategoryButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.buttonSideInset),
            addCategoryButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Constants.buttonSideInset),
            addCategoryButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -Constants.buttonBottomInset),
            addCategoryButton.heightAnchor.constraint(equalToConstant: Constants.buttonHeight)
        ])
       addCategoryButton.addTarget(self, action: #selector(addButtonTapped(_:)), for: .touchUpInside)
    }

    @objc private func addButtonTapped(_ sender: UIButton) {
        let newCategory = AddCategoryViewController()
        newCategory.modalPresentationStyle = .pageSheet
        if let sheet = newCategory.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.preferredCornerRadius = Constants.sheetCornerRadius
            sheet.prefersGrabberVisible = false
        }
        
        //MARK: - получаем название новой категории
        newCategory.onCategoryAdded = { [weak self] name in
            self?.viewModel.addCategory(title: name)
        }   // получаем из стора
        
        present(newCategory, animated: true)
    }
    
    private func setupStar(){
        star = {
            let imageView = UIImageView()
            imageView.image = UIImage(named: "star")
            imageView.translatesAutoresizingMaskIntoConstraints = false
            imageView.contentMode = .scaleAspectFit
            return imageView
        }()
        view.addSubview(star)
        
        NSLayoutConstraint.activate([
            star.topAnchor.constraint(equalTo: textLabel.bottomAnchor, constant: Constants.placeholderTopSpacing),
            star.centerXAnchor.constraint(equalTo: view.centerXAnchor)])
    }
    
    func setupCenterText(){
        centerText.numberOfLines = 0
        centerText.text = NSLocalizedString("category.emptyState.title", comment: "Empty state text on the Category screen when there are no categories")
        centerText.textColor = .ypBlack
        centerText.font = .systemFont(ofSize: Constants.placeholderFontSize, weight: .medium)
        centerText.textAlignment = .center
        
        centerText.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(centerText)
        
        centerText.topAnchor.constraint(equalTo: star.bottomAnchor, constant: Constants.placeholderTextSpacing).isActive = true
        centerText.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
    }
    
    func setupTableView() {
            tableView.backgroundColor = .clear
            tableView.rowHeight = Constants.rowHeight
            tableView.register(CategoryCell.self, forCellReuseIdentifier: CategoryCell.reuseIdentifier)   // своя ячейка
            tableView.dataSource = self
            tableView.delegate = self
            
            tableView.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(tableView)
            
            NSLayoutConstraint.activate([
                tableView.topAnchor.constraint(equalTo: textLabel.bottomAnchor, constant: Constants.tableTopSpacing),
                tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.sideInset),
                tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Constants.sideInset),
                tableView.bottomAnchor.constraint(equalTo: addCategoryButton.topAnchor, constant: -Constants.tableBottomSpacing)
            ])
        }

    //MARK: - обработка фона
    func updatePlaceholder() {
        let isEmpty = viewModel.isEmpty
        star.isHidden = !isEmpty
        centerText.isHidden = !isEmpty
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .ypWhite
        setupTextLabel()
        setupAddCategoryButton()
        setupStar()
        setupCenterText()
        setupTableView()
        
        bindViewModel()   // подписываемся на ViewModel
        updatePlaceholder()   // первый показ: категории уже загружены в init ViewModel
    }
    
    //MARK: - байндинги
    private func bindViewModel() {
        // список изменился - перерисовываем таблицу и фон
        viewModel.onCategoriesChanged = { [weak self] in
            self?.tableView.reloadData()
            self?.updatePlaceholder()
        }
        
        // выбрали категорию - отдаем название наружу и закрываем экран
        viewModel.onCategorySelected = { [weak self] title in
            self?.onCategorySelected?(title)
            self?.dismiss(animated: true)
        }
    }
}

// MARK: - UITableViewDataSource
extension CategoryViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.numberOfRows()
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: CategoryCell.reuseIdentifier, for: indexPath
        ) as? CategoryCell else {
            return UITableViewCell()
        }
        cell.configure(with: viewModel.cellModel(at: indexPath.row))   // данные для ячейки берем из ViewModel
        return cell
    }
}

// MARK: - UITableViewDelegate
extension CategoryViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        viewModel.selectCategory(at: indexPath.row)   // выбор обрабатывает ViewModel
    }
}
