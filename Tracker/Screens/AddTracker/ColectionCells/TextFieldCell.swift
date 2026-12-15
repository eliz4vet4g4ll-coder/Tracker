import UIKit

// MARK: - Constants
private enum Constants {
    static let cornerRadius: CGFloat = 16   // скругление поля
    static let sideInset: CGFloat = 16   // отступ текста от краёв
}

final class TextFieldCell: UICollectionViewCell {

    // MARK: - Static Properties

    static let identifier = "TextFieldCell"

    // MARK: - Public Properties

    // Вызывается при каждом изменении текста в поле
    var onTextChanged: ((String) -> Void)?

    // MARK: - Private Properties

    private lazy var textField: UITextField = {
        let textField = UITextField()
        textField.placeholder = NSLocalizedString("newHabit.name.placeholder", comment: "Placeholder of the tracker name text field")
        textField.addTarget(self, action: #selector(textDidChange), for: .editingChanged)
        return textField
    }()

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Public Methods

    func configure(text: String) {
        textField.text = text
    }

    // MARK: - Private Methods

    private func setupUI() {
        configureAppearance()
        addSubviews()
        setupConstraints()
    }

    private func configureAppearance() {
        contentView.backgroundColor = .ypBackground
        contentView.layer.cornerRadius = Constants.cornerRadius
        contentView.layer.masksToBounds = true
    }

    private func addSubviews() {
        [textField].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            textField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.sideInset),
            textField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.sideInset),
            textField.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    // MARK: - Actions

    @objc private func textDidChange() {
        onTextChanged?(textField.text ?? "")
    }
}
