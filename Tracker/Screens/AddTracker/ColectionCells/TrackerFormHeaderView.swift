import UIKit

// MARK: - Constants
private enum Constants {
    static let titleFontSize: CGFloat = 19   // размер шрифта заголовка
    static let titleLeadingInset: CGFloat = 28   // отступ заголовка слева
}

final class TrackerFormHeaderView: UICollectionReusableView {

    // MARK: - Static Properties

    static let identifier = "TrackerFormHeaderView"

    // MARK: - Private Properties

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: Constants.titleFontSize, weight: .bold)
        return label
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

    func configure(title: String) {
        titleLabel.text = title
    }

    // MARK: - Private Methods

    private func setupUI() {
        addSubviews()
        setupConstraints()
    }

    private func addSubviews() {
        [titleLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Constants.titleLeadingInset),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
}
