import UIKit

// MARK: - Constants
private enum Constants {
    static let cornerRadius: CGFloat = 8   // скругление квадрата и рамки
    static let colorSize: CGFloat = 40   // размер цветного квадрата
    static let selectedBorderWidth: CGFloat = 3   // толщина рамки у выбранного цвета
    static let borderAlpha: CGFloat = 0.3   // прозрачность рамки
}

final class ColorCell: UICollectionViewCell {

    // MARK: - Static Properties

    static let identifier = "ColorCell"

    // MARK: - Private Properties
    // замыкание - создание окошка
    private let colorView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = Constants.cornerRadius
        view.layer.masksToBounds = true
        return view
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
    // заполнение ячейки
    func configure(color: UIColor, isSelected: Bool) {
        colorView.backgroundColor = color
        contentView.layer.borderWidth = isSelected ? Constants.selectedBorderWidth : 0
        contentView.layer.borderColor = color.withAlphaComponent(Constants.borderAlpha).cgColor
    }

    // MARK: - Private Methods

    private func setupUI() {
        configureAppearance()
        addSubviews()
        setupConstraints()
    }

    private func configureAppearance() {
        contentView.layer.cornerRadius = Constants.cornerRadius
        contentView.layer.masksToBounds = true
    }

    private func addSubviews() {
        [colorView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            colorView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            colorView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            colorView.widthAnchor.constraint(equalToConstant: Constants.colorSize),
            colorView.heightAnchor.constraint(equalToConstant: Constants.colorSize)
        ])
    }
}
