import UIKit

// MARK: - Constants
private enum Constants {
    static let cornerRadius: CGFloat = 16   // скругление ячейки
    static let sideInset: CGFloat = 16   // отступ от краёв ячейки
}

final class ScheduleCell: UITableViewCell {
    static let identifier = "ScheduleCell"
    
    let titleLabel = UILabel()
    let daySwitch = UISwitch()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        selectionStyle = .none
        
        // фон и скругления у самой ячейки, а не у contentView
        backgroundColor = .ypBackground
        layer.masksToBounds = true
        layer.cornerRadius = Constants.cornerRadius
        
        daySwitch.onTintColor = .ypBlue
        
        [titleLabel, daySwitch].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.sideInset),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            
            daySwitch.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.sideInset),
            daySwitch.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
}
