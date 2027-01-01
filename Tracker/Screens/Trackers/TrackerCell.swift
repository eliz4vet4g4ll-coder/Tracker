import UIKit

// MARK: - Constants
private enum Constants {
    static let cardHeight: CGFloat = 90   // высота цветной карточки
    static let cardCornerRadius: CGFloat = 16   // скругление карточки
    static let innerInset: CGFloat = 12   // отступы внутри карточки
    static let textFontSize: CGFloat = 12   // шрифт названия и счётчика дней
    static let emojiFontSize: CGFloat = 16   // размер эмодзи
    static let nameMaxLines = 2   // максимум строк в названии
    static let plusButtonSize: CGFloat = 34   // размер кнопки «+»
    static let plusButtonTopSpacing: CGFloat = 8   // отступ кнопки от карточки
    static let doneAlpha: CGFloat = 0.3   // прозрачность кнопки, когда трекер выполнен
}

final class TrackerCell: UICollectionViewCell {
    static let identifier = "TrackerCell"
    
    var daylyCouner = 0 {
        didSet {
            let daysString = String.localizedStringWithFormat(
                NSLocalizedString("numberOfDays", comment: "Number of checked days"),
                daylyCouner
            )
            daysLabel.text = daysString
        }
    }
    
    var isDone: Bool = false {
        didSet {
            updatePlusButton()
        }
    }
    
    let cardView = UIView()
    let nameLabel = UILabel()
    let daysLabel = UILabel()
    let emojiLabel = UILabel()
    
    var onPlusTapped: (() -> Void)?
    let plusButton = UIButton(type: .system)
    
    var baseColor = UIColor.colorSelection5{
        didSet {
                cardView.backgroundColor = baseColor
                updatePlusButton()
            }
    }
    
    // MARK: Кнопка добавления трекера
    
    func setupPlusButton(){
        plusButton.setTitle("+", for: .normal)
        plusButton.setTitleColor(.ypWhite, for: .normal)
        plusButton.backgroundColor = cardView.backgroundColor
        plusButton.layer.cornerRadius = Constants.plusButtonSize / 2
        
        plusButton.addTarget(self, action: #selector(plusButtonAction(_:)), for: .touchUpInside)
    }
    
    @objc func plusButtonAction(_ sender: UIButton) {
        onPlusTapped?()
    }
    
    private func updatePlusButton() {
        if isDone {
            // светлее + галочка
            plusButton.backgroundColor = baseColor.withAlphaComponent(Constants.doneAlpha)
            plusButton.setTitle(nil, for: .normal)
            plusButton.setImage(UIImage(systemName: "checkmark"), for: .normal)
            plusButton.tintColor = .ypWhite
        } else {
            // обычная кнопка с плюсом
            plusButton.backgroundColor = baseColor
            plusButton.setImage(nil, for: .normal)
            plusButton.setTitle("+", for: .normal)
        }
    }
    
    // MARK: показ на экране
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        // окошко трекера
        cardView.backgroundColor = .colorSelection5
        cardView.layer.cornerRadius = Constants.cardCornerRadius
        
        // название
        nameLabel.font = .systemFont(ofSize: Constants.textFontSize, weight: .medium)
        nameLabel.textColor = .white
        nameLabel.numberOfLines = Constants.nameMaxLines
        
        // эмодзи
        emojiLabel.font = .systemFont(ofSize: Constants.emojiFontSize)
        emojiLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(emojiLabel)
        
        // счетчик дней
        daysLabel.font = .systemFont(ofSize: Constants.textFontSize, weight: .medium)
        
        setupPlusButton()
        
        
        [cardView, daysLabel, plusButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        cardView.addSubview(nameLabel)
        
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.heightAnchor.constraint(equalToConstant: Constants.cardHeight),
            
            nameLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: Constants.innerInset),
            nameLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -Constants.innerInset),
            nameLabel.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -Constants.innerInset),
            
            emojiLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: Constants.innerInset),
            emojiLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: Constants.innerInset),
            
            daysLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Constants.innerInset),
            daysLabel.centerYAnchor.constraint(equalTo: plusButton.centerYAnchor),
            
            plusButton.topAnchor.constraint(equalTo: cardView.bottomAnchor, constant: Constants.plusButtonTopSpacing),
            plusButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Constants.innerInset),
            plusButton.widthAnchor.constraint(equalToConstant: Constants.plusButtonSize),
            plusButton.heightAnchor.constraint(equalToConstant: Constants.plusButtonSize)
        ])
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }
}
