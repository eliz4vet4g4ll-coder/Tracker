import UIKit

final class CategoryCell: UITableViewCell {
    static let reuseIdentifier = "CategoryCell"   // по id находит ячейку

    // MARK: - UI
    private let titleLabel = UILabel()   // название категории
    private let checkmark = UIImageView(image: UIImage(systemName: "checkmark"))   // галочка выбраннa

    // MARK: - Init
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        backgroundColor = .ypDayBackground
        selectionStyle = .none  // не подсвечивается при нажатии

        setCheckmark()
        setTitleLabel()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Layouts
    private func setTitleLabel() {
        titleLabel.font = .systemFont(ofSize: 17)
        titleLabel.textColor = .ypBlack

        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: checkmark.leadingAnchor, constant: -8),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    private func setCheckmark() {
        checkmark.tintColor = .ypBlue

        checkmark.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(checkmark)

        NSLayoutConstraint.activate([
            checkmark.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            checkmark.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    // MARK: - заполняем ячейку данными из ViewModel
    func configure(with model: CategoryCellModel) {
        titleLabel.text = model.title
        checkmark.isHidden = !model.isSelected  // галочка
    }
}
