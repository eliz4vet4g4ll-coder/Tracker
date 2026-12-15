import UIKit

// MARK: - Constants
private enum Constants {
    static let height: CGFloat = 90   // высота карточки
    static let cornerRadius: CGFloat = 16   // скругление
    static let borderWidth: CGFloat = 1   // толщина градиентной рамки
    static let inset: CGFloat = 12   // отступы внутри карточки
    static let valueFontSize: CGFloat = 34   // шрифт числа
    static let titleFontSize: CGFloat = 12   // шрифт подписи
    static let titleTopSpacing: CGFloat = 7   // от числа до подписи
    static let gradientHexColors = ["FD4C49", "46E69D", "007BFA"]   // красный → зелёный → синий
}

// карточка: большое число + подпись, рамка-градиент
final class StatisticsCardView: UIView {

    // MARK: - Private Properties
    private let valueLabel = UILabel()
    private let titleLabel = UILabel()
    private let gradientLayer = CAGradientLayer()
    private let borderShape = CAShapeLayer()

    // MARK: - Initialization
    init() {
        super.init(frame: .zero)
        setupGradientBorder()
        setupLabels()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Public Methods
    func configure(value: Int, title: String) {
        valueLabel.text = "\(value)"
        titleLabel.text = title
    }

    // MARK: - Layout
    // вызывается, когда у карточки появился или поменялся размер
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
        borderShape.path = UIBezierPath(
            roundedRect: bounds.insetBy(dx: Constants.borderWidth / 2, dy: Constants.borderWidth / 2),
            cornerRadius: Constants.cornerRadius
        ).cgPath
    }

    // MARK: - Private Methods
    private func setupGradientBorder() {
        gradientLayer.colors = Constants.gradientHexColors.compactMap { UIColor(hex: $0)?.cgColor }
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)   // слева
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)     // направо

        borderShape.lineWidth = Constants.borderWidth
        borderShape.fillColor = UIColor.clear.cgColor   // внутри пусто
        borderShape.strokeColor = UIColor.black.cgColor   // цвет не важен — это только форма

        gradientLayer.mask = borderShape   // градиент виден только там, где линия рамки
        layer.addSublayer(gradientLayer)
    }

    private func setupLabels() {
        valueLabel.font = .systemFont(ofSize: Constants.valueFontSize, weight: .bold)
        valueLabel.textColor = .ypBlack

        titleLabel.font = .systemFont(ofSize: Constants.titleFontSize, weight: .medium)
        titleLabel.textColor = .ypBlack

        [valueLabel, titleLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: Constants.height),

            valueLabel.topAnchor.constraint(equalTo: topAnchor, constant: Constants.inset),
            valueLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Constants.inset),

            titleLabel.topAnchor.constraint(equalTo: valueLabel.bottomAnchor, constant: Constants.titleTopSpacing),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Constants.inset)
        ])
    }
}
