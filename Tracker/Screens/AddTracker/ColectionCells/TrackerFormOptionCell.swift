import UIKit

// MARK: - Constants
private enum Constants {
    static let fontSize: CGFloat = 17   // размер шрифта названия и подписи
    static let textSpacing: CGFloat = 2   // расстояние между названием и подписью
    static let highlightedAlpha: CGFloat = 0.6   // прозрачность при нажатии
    static let cornerRadius: CGFloat = 16   // скругление ячейки
    static let sideInset: CGFloat = 16   // отступ от краёв ячейки
    static let separatorHeight: CGFloat = 0.5   // толщина разделителя
}

final class TrackerFormOptionCell: UICollectionViewCell {

    // MARK: - Static Properties

    static let identifier = "TrackerFormOptionCell"

    // MARK: - Private Properties

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: Constants.fontSize)
        return label
    }()

    /// Серая подпись: выбранная категория / дни расписания
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: Constants.fontSize)
        label.textColor = .systemGray
        return label
    }()

    private let arrowImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(systemName: "chevron.right"))
        imageView.tintColor = .systemGray
        return imageView
    }()

    private let separatorView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray3
        return view
    }()

    private lazy var textStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        stack.axis = .vertical
        stack.spacing = Constants.textSpacing
        return stack
    }()

    // MARK: - Overrides

    override var isHighlighted: Bool {
        didSet { contentView.alpha = isHighlighted ? Constants.highlightedAlpha : 1 }
    }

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

    func configure(title: String, subtitle: String?, isLast: Bool) {
        titleLabel.text = title
        subtitleLabel.text = subtitle
        subtitleLabel.isHidden = (subtitle == nil)

        separatorView.isHidden = isLast
        contentView.layer.maskedCorners = isLast
            ? [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
            : [.layerMinXMinYCorner, .layerMaxXMinYCorner]
    }

    // MARK: - Private Methods

    private func setupUI() {
        configureAppearance()
        addSubviews()
        setupConstraints()
    }

    private func configureAppearance() {
        contentView.backgroundColor = .systemGray6
        contentView.layer.masksToBounds = true
        contentView.layer.cornerRadius = Constants.cornerRadius
    }

    private func addSubviews() {
        [textStack, arrowImageView, separatorView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            textStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.sideInset),
            textStack.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            arrowImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.sideInset),
            arrowImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            separatorView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.sideInset),
            separatorView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.sideInset),
            separatorView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            separatorView.heightAnchor.constraint(equalToConstant: Constants.separatorHeight)
        ])
    }
}
