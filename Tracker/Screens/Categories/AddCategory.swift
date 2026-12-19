import UIKit

// MARK: - Constants
private enum Constants {
    static let titleFontSize: CGFloat = 16   // размер шрифта заголовка
    static let titleTopInset: CGFloat = 27   // отступ заголовка сверху
    static let cornerRadius: CGFloat = 16   // скругление поля и кнопки
    static let textPadding: CGFloat = 16   // отступ текста внутри поля слева
    static let textFieldTopSpacing: CGFloat = 38   // расстояние от заголовка до поля
    static let textFieldHeight: CGFloat = 75   // высота поля
    static let sideInset: CGFloat = 16   // отступ поля от краёв
    static let buttonHeight: CGFloat = 60   // высота кнопки
    static let buttonSideInset: CGFloat = 20   // отступ кнопки от краёв
    static let buttonBottomInset: CGFloat = 16   // отступ кнопки снизу
}

final class AddCategoryViewController: UIViewController, UITextFieldDelegate {
    var onCategoryAdded: ((String) -> Void)?
    
    private let titleLabel = UILabel()
    private let textField = UITextField()
    private let doneButton = UIButton(type: .system)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .ypWhite
        
        setupTitle()
        setupText()
        setupDoneButton()
    }
    
    private func setupTitle() {
        titleLabel.text = NSLocalizedString("newCategory.title", comment: "Title of the New category screen")
        titleLabel.font = .systemFont(ofSize: Constants.titleFontSize, weight: .medium)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.topAnchor, constant: Constants.titleTopInset),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    private func setupText() {
        textField.placeholder = NSLocalizedString("newCategory.name.placeholder", comment: "Placeholder of the category name text field")
        textField.backgroundColor = UIColor.systemGray6
        textField.layer.cornerRadius = Constants.cornerRadius
        textField.layer.masksToBounds = true
        textField.returnKeyType = .done
        textField.delegate = self
        textField.addTarget(self, action: #selector(nameChanged(_:)), for: .editingChanged)
        
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: Constants.textPadding, height: 0))
        textField.leftViewMode = .always
        
        textField.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(textField)
        
        NSLayoutConstraint.activate([
            textField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: Constants.textFieldTopSpacing),
            textField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.sideInset),
            textField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Constants.sideInset),
            textField.heightAnchor.constraint(equalToConstant: Constants.textFieldHeight)
        ])
    }
    
    private func setupDoneButton() {
        doneButton.setTitle(NSLocalizedString("button.done", comment: "Title of the Done button"), for: .normal)
        doneButton.setTitleColor(.ypWhite, for: .normal)
        doneButton.backgroundColor = .ypGray
        doneButton.layer.cornerRadius = Constants.cornerRadius
        doneButton.isEnabled = false
        doneButton.addTarget(self, action: #selector(doneBtnTapped), for: .touchUpInside)
        
        doneButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(doneButton)
        
        NSLayoutConstraint.activate([
            doneButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.buttonSideInset),
            doneButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Constants.buttonSideInset),
            doneButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -Constants.buttonBottomInset),
            doneButton.heightAnchor.constraint(equalToConstant: Constants.buttonHeight)
        ])
    }
    
    @objc private func nameChanged(_ sender: UITextField) {
        let isFilled = !(sender.text ?? "").isEmpty
        doneButton.isEnabled = isFilled
        doneButton.backgroundColor = isFilled ? .ypBlack : .ypGray
    }
    
    @objc private func doneBtnTapped() {
        let name = textField.text ?? ""
        onCategoryAdded?(name)
        dismiss(animated: true)
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}
