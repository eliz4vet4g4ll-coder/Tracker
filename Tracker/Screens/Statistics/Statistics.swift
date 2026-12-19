import UIKit

// MARK: - Constants
private enum Constants {
    static let titleFontSize: CGFloat = 34   // размер большого заголовка
    static let titleTopInset: CGFloat = 44   // отступ заголовка сверху
    static let sideInset: CGFloat = 16   // отступ от края экрана
    static let placeholderFontSize: CGFloat = 12   // шрифт текста под картинкой
    static let placeholderTextSpacing: CGFloat = 8   // расстояние от картинки до текста
    static let firstCardTopSpacing: CGFloat = 77   // расстояние от заголовка до первой карточки
}

final class StatisticsViewController: UIViewController {
    // MARK: - Private Properties
    private let trackerRecordStore: TrackerRecordStore
    private let completedCard = StatisticsCardView()
    
    private var emptyStatistics = UIImageView()
    private var textLabel = UILabel()
    private var screenTitle = UILabel()
    
    
    // MARK: - Initialization
    init(trackerRecordStore: TrackerRecordStore) {
            self.trackerRecordStore = trackerRecordStore
            super.init(nibName: nil, bundle: nil)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            nil
        }
    
    
    // MARK: - Lifecycle
    override func viewDidLoad(){
        super.viewDidLoad()
        view.backgroundColor = .ypWhite
        
        setupEmptyStatisticsImg()
        setupText()
        setupScreenTitle()
        setupCard(completedCard, below: screenTitle, spacing: Constants.firstCardTopSpacing)
    }
    
    override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            updateStatistics()
        }

    // MARK: - Setup UI
    private func setupScreenTitle(){
        screenTitle.text = NSLocalizedString("statistics.title", comment: "Title of page")
        screenTitle.textColor = .ypBlack
        screenTitle.font = .systemFont(ofSize: Constants.titleFontSize, weight: .bold)
        
        screenTitle.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(screenTitle)
        
        screenTitle.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor, constant: Constants.titleTopInset).isActive = true
        // screenTitle.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
        screenTitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.sideInset).isActive = true
    }
    
    private func setupEmptyStatisticsImg(){
        emptyStatistics = {
            let imageView = UIImageView()
            imageView.image = UIImage(named: "emptyStatistics")
            imageView.translatesAutoresizingMaskIntoConstraints = false
            imageView.contentMode = .scaleAspectFit
            return imageView
        }()
        view.addSubview(emptyStatistics)
        
        NSLayoutConstraint.activate([
            emptyStatistics.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStatistics.centerYAnchor.constraint(equalTo: view.centerYAnchor)])
    }
    
    private func setupText(){
        textLabel.text = NSLocalizedString("statistics.emptyState.title", comment: "Empty state text on the Statistics screen when there are no data")
        textLabel.textColor = .ypBlack
        textLabel.font = .systemFont(ofSize: Constants.placeholderFontSize, weight: .medium)
        
        textLabel.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(textLabel)
        
        textLabel.topAnchor.constraint(equalTo: emptyStatistics.bottomAnchor, constant: Constants.placeholderTextSpacing).isActive = true
        textLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
        // textLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: 16).isActive = true
    }
    
    // MARK: - Cards
    private func setupCard(_ card: StatisticsCardView, below topView: UIView, spacing: CGFloat) {
        card.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(card)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: topView.bottomAnchor, constant: spacing),
            card.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.sideInset),
            card.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Constants.sideInset)
        ])
    }

    private func updateStatistics() {
        let completedCount = trackerRecordStore.records.count
        completedCard.configure(
            value: completedCount,
            title: NSLocalizedString("statistics.completed", comment: "Completed trackers statistic")
        )

        let isEmpty = completedCount == 0
        completedCard.isHidden = isEmpty
        emptyStatistics.isHidden = !isEmpty
        textLabel.isHidden = !isEmpty
    }
}
