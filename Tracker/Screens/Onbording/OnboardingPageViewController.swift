import UIKit

// MARK: - Constants
private enum Constants {
    static let textFontSize: CGFloat = 32   // размер шрифта текста
    static let textTopInset: CGFloat = 432   // отступ текста сверху
    static let sideInset: CGFloat = 16   // отступ текста от краёв
}

final class OnboardingPageViewController: UIViewController {

    // входящие данные
    private let imageName: String
    private let titleText: String

    // UI
    private let backgroundImageView = UIImageView()
    private let text = UILabel()

    // MARK: - Initialization

    init(imageName: String, text: String) {
        self.imageName = imageName
        self.titleText = text
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - viewDidLoad

    override func viewDidLoad() {
        super.viewDidLoad()

        setupBackgroundImage()
        setupText()
    }

    // MARK: - Настройка экрана

    private func setupBackgroundImage() {
        backgroundImageView.image = UIImage(named: imageName)
        backgroundImageView.contentMode = .scaleAspectFill

        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundImageView)

        NSLayoutConstraint.activate([
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func setupText() {
        text.text = titleText
        text.font = UIFont.systemFont(ofSize: Constants.textFontSize, weight: .bold)
        text.numberOfLines = 0
        text.textAlignment = .center

        text.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(text)

        NSLayoutConstraint.activate([
            text.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: Constants.textTopInset),
            text.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.sideInset),
            text.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Constants.sideInset)
        ])
    }
}


