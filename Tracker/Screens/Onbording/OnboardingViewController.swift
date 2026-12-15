import UIKit

// MARK: - Constants
private enum Constants {
    static let buttonCornerRadius: CGFloat = 16   // скругление кнопки
    static let buttonHeight: CGFloat = 60   // высота кнопки
    static let buttonSideInset: CGFloat = 20   // отступ кнопки от краёв
    static let buttonBottomInset: CGFloat = 50   // отступ кнопки снизу
    static let pageControlBottomSpacing: CGFloat = 24   // расстояние от точек до кнопки
}

final class OnboardingViewController: UIPageViewController{
    
    // MARK: - Private Properties
    private lazy var startButton: UIButton = {
        let button = UIButton()

        button.setTitle(NSLocalizedString("onboarding.button", comment: "Title of the button that finishes onboarding"), for: .normal)
        button.setTitleColor(.ypWhite, for: .normal)
        button.backgroundColor = .ypBlack
        button.layer.cornerRadius = Constants.buttonCornerRadius
        button.translatesAutoresizingMaskIntoConstraints = false

        button.addTarget(
            self,
            action: #selector(startButtonTapped),
            for: .touchUpInside
        )

        return button
    }()
    // регистрация страниц
    private lazy var pages: [UIViewController] = [
        OnboardingPageViewController(imageName: "OnboardingBlueScreen",
                         text: NSLocalizedString("onboarding.page1.text", comment: "Text on the first onboarding page")),
        OnboardingPageViewController(imageName: "OnboardingRedScreen",
                         text: NSLocalizedString("onboarding.page2.text", comment: "Text on the second onboarding page"))
    ]
    
    // счетчик страниц
    private lazy var pageControl: UIPageControl = {
        let pageControl = UIPageControl()
        pageControl.numberOfPages = pages.count
        pageControl.currentPage = 0
            
        pageControl.currentPageIndicatorTintColor = .ypBlack
        pageControl.pageIndicatorTintColor = .ypGray
            
        pageControl.translatesAutoresizingMaskIntoConstraints = false
        return pageControl
    }()
    
    // MARK: - Lifecycle (viewDidLoad)
    override func viewDidLoad() {
        super.viewDidLoad()
        
        overrideUserInterfaceStyle = .light   // экран всегда в светлой теме
        
        setupStartButton()
        setupPageViewController()
    }
    
    // MARK: - Private Methods
    //устанавливаем TrackerPageViewController собственным DataSource
    private func setupPageViewController(){
        dataSource = self
        delegate = self
        
        if let first = pages.first {
            setViewControllers([first], direction: .forward, animated: true, completion: nil)
            
        // границы pageControl
        view.addSubview(pageControl)
        
        NSLayoutConstraint.activate([
            pageControl.bottomAnchor.constraint(equalTo: startButton.topAnchor, constant: -Constants.pageControlBottomSpacing),
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
        }
    }
    
    // MARK: - Actions (startButtun)
    private func setupStartButton(){
        startButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(startButton)
        
        NSLayoutConstraint.activate([
            startButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.buttonSideInset),
            startButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Constants.buttonSideInset),
            startButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -Constants.buttonBottomInset),
            startButton.heightAnchor.constraint(equalToConstant: Constants.buttonHeight)
        ])
    }

    @objc private func startButtonTapped(_ sender: UIButton) {
        guard let window = view.window else { return }

        window.rootViewController = TabBarController(
            trackerStore: DatabaseStore.shared.trackerStore,
            trackerCategoryStore: DatabaseStore.shared.trackerCategoryStore,
            trackerRecordStore: DatabaseStore.shared.trackerRecordStore
        )
    }
}


// MARK: - UIPageViewControllerDataSource
extension OnboardingViewController: UIPageViewControllerDataSource {
    func pageViewController(_ pageViewController: UIPageViewController,
                            viewControllerBefore viewController: UIViewController) -> UIViewController? {
        //возвращаем предыдущий (относительно переданного viewController) дочерний контроллер
        guard let viewControllerIndex = pages.firstIndex(of: viewController) else {
            return nil
        }
        
        let previousIndex = viewControllerIndex - 1
        
        guard previousIndex >= 0 else {
            return nil
        }
        
        return pages[previousIndex]
    }
    
    func pageViewController(_ pageViewController: UIPageViewController,
                            viewControllerAfter viewController: UIViewController) -> UIViewController? {
        //возвращаем следующий (относительно переданного viewController) дочерний контроллер
        guard let viewControllerIndex = pages.firstIndex(of: viewController) else {
            return nil
        }
        
        let nextIndex = viewControllerIndex + 1
        
        guard nextIndex < pages.count else {
            return nil
        }
        return pages[nextIndex]
    }
}


// MARK: - UIPageViewControllerDelegate
extension OnboardingViewController: UIPageViewControllerDelegate {
    // смена индикатора страницы
    func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
            
        if let currentViewController = pageViewController.viewControllers?.first,
           let currentIndex = pages.firstIndex(of: currentViewController) {
            pageControl.currentPage = currentIndex
        }
    }
}
