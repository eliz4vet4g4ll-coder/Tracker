import UIKit

// MARK: - Constants
private enum Constants {
    static let titleFontSize: CGFloat = 19   // размер шрифта заголовка
    static let titleLeadingInset: CGFloat = 28   // отступ заголовка слева
}

final class TrackerHeaderView: UICollectionReusableView {
    static let identifier = "TrackerHeaderView"
    
    let titleLabel = UILabel()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        titleLabel.font = .systemFont(ofSize: Constants.titleFontSize, weight: .bold)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: Constants.titleLeadingInset),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
}
