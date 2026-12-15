import UIKit

// MARK: - Constants
private enum Constants {
    static let titleFontSize: CGFloat = 17   // размер шрифта названия
    static let sideInset: CGFloat = 16   // отступ от краёв ячейки
    static let titleToCheckmarkSpacing: CGFloat = 8   // расстояние от текста до галочки
}

final class CategoryCell: UITableViewCell {
    static let reuseIdentifier = "CategoryCell"   // по id находит ячейку

    // MARK: - UI
    private let titleLabel = UILabel()   // название категории
    private let checkmark = UIImageView(image: UIImage(systemName: "checkmark"))   // галочка выбраннa

    // MARK: - Init
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        backgroundColor = .ypBackground
        selectionStyle = .none  // не подсвечивается при нажатии

        setupCheckmark()
        setupTitleLabel()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Layouts
    private func setupTitleLabel() {
        titleLabel.font = .systemFont(ofSize: Constants.titleFontSize)
        titleLabel.textColor = .ypBlack

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.sideInset),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: checkmark.leadingAnchor, constant: -Constants.titleToCheckmarkSpacing),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    private func setupCheckmark() {
        checkmark.tintColor = .ypBlue

        checkmark.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(checkmark)

        NSLayoutConstraint.activate([
            checkmark.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.sideInset),
            checkmark.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    // MARK: - заполняем ячейку данными из ViewModel
    func configure(with model: CategoryCellModel) {
        titleLabel.text = model.title
        checkmark.isHidden = !model.isSelected  // галочка
    }
}
