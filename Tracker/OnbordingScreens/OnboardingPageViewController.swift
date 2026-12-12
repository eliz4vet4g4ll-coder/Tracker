import UIKit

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

        setBackgroundImage()
        setText()
    }

    // MARK: - Настройка экрана

    private func setBackgroundImage() {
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

    private func setText() {
        text.text = titleText
        text.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        text.numberOfLines = 0
        text.textAlignment = .center

        text.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(text)

        NSLayoutConstraint.activate([
            text.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 432),
            text.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            text.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16)
        ])
    }
}


