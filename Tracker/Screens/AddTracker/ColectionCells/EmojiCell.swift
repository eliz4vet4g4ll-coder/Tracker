import UIKit

final class EmojiCell: UICollectionViewCell {

    // MARK: - Static Properties

    static let identifier = "EmojiCell"

    // MARK: - Private Properties
    // замыкание
    private let emojiLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 32)
        label.textAlignment = .center
        return label
    }()

    // MARK: - Initialization

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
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
        contentView.layer.cornerRadius = 16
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
