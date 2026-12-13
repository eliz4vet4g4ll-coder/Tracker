import UIKit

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
    func setTextLAbel(){
        textLabel.text = NSLocalizedString("category.title", comment: "Title of the Category screen")
        textLabel.font = .systemFont(ofSize: 16, weight: .medium)
        textLabel.textColor = .label
        textLabel.numberOfLines = 0
        
        textLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(textLabel)
        
        textLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 13).isActive = true
        textLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
    }
    
    func setAddCategoryButton(){
        addCategoryButton.setTitle(NSLocalizedString("category.addButton", comment: "Title of the Add category button"), for: .normal)
        addCategoryButton.setTitleColor(.ypWhite, for: .normal)
        addCategoryButton.backgroundColor = .ypBlack
        addCategoryButton.layer.cornerRadius = 16
        
        addCategoryButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(addCategoryButton)
        
        NSLayoutConstraint.activate([
            addCategoryButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            addCategoryButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addCategoryButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            addCategoryButton.heightAnchor.constraint(equalToConstant: 60)
        ])
       addCategoryButton.addTarget(self, action: #selector(addButtonTapped(_:)), for: .touchUpInside)
    }

    @objc private func addButtonTapped(_ sender: UIButton) {
        let newCategory = AddCategoryViewController()
        newCategory.modalPresentationStyle = .pageSheet
        if let sheet = newCategory.sheetPresentationController {
            sheet.detents = [.large()]
            sheet.preferredCornerRadius = 16
            sheet.prefersGrabberVisible = false
        }
        
        //MARK: - получаем название новой категории
        newCategory.onCategoryAdded = { [weak self] name in
            self?.viewModel.addCategory(title: name)
        }   // получаем из стора
        
        present(newCategory, animated: true)
    }
    
    private func setStar(){
        star = {
            let imageView = UIImageView()
            imageView.image = UIImage(named: "star")
            imageView.translatesAutoresizingMaskIntoConstraints = false
            imageView.contentMode = .scaleAspectFit
            return imageView
        }()
        view.addSubview(star)
        
        NSLayoutConstraint.activate([
            star.topAnchor.constraint(equalTo: textLabel.bottomAnchor, constant: 232),
            star.centerXAnchor.constraint(equalTo: view.centerXAnchor)])
    }
    
    func setSenterText(){
        centerText.numberOfLines = 0
        centerText.text = NSLocalizedString("category.emptyState.title", comment: "Empty state text on the Category screen when there are no categories")
        centerText.textColor = .ypBlack
        centerText.font = .systemFont(ofSize: 12, weight: .medium)
        centerText.textAlignment = .center
        
        centerText.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(centerText)
        
        centerText.topAnchor.constraint(equalTo: star.bottomAnchor, constant: 8).isActive = true
        centerText.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
    }
    
    func setTableView() {
            tableView.backgroundColor = .clear
            tableView.rowHeight = 75
            tableView.register(CategoryCell.self, forCellReuseIdentifier: CategoryCell.reuseIdentifier)   // своя ячейка
            tableView.dataSource = self
            tableView.delegate = self
            
            tableView.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(tableView)
            
            NSLayoutConstraint.activate([
                tableView.topAnchor.constraint(equalTo: textLabel.bottomAnchor, constant: 38),
                tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
                tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
                tableView.bottomAnchor.constraint(equalTo: addCategoryButton.topAnchor, constant: -16)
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
        view.backgroundColor = .white
        
        setTextLAbel()
        setAddCategoryButton()
        setStar()
        setSenterText()
        setTableView()
        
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
