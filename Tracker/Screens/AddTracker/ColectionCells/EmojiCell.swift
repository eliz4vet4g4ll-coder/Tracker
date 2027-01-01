import UIKit

// MARK: - Constants
private enum Constants {
    static let emojiFontSize: CGFloat = 32   // размер эмодзи
    static let cornerRadius: CGFloat = 16   // скругление фона выбранной ячейки
}

final class EmojiCell: UICollectionViewCell {

    // MARK: - Static Properties

    static let identifier = "EmojiCell"

    // MARK: - Private Properties
    // замыкание
    private let emojiLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: Constants.emojiFontSize)
        label.textAlignment = .center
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
    // если выбрано
    func configure(emoji: String, isSelected: Bool) {
        emojiLabel.text = emoji
        contentView.backgroundColor = isSelected ? .ypLightGray : .clear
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
        [emojiLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            emojiLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            emojiLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
}
