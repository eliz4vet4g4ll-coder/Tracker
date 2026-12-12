import UIKit

final class TrackerPageViewController: UIPageViewController, UIPageViewControllerDataSource, UIPageViewControllerDelegate{
    
    var startButtun = UIButton()

    // регистрация страниц
    lazy var pages: [UIViewController] = [
        OnboardingScreens(imageName: "OnbordingBlueScreen",
                         text: "Отслеживайте только то, что хотите"),
        OnboardingScreens(imageName: "OnbordingRedScreen",
                         text: "Даже если это не литры воды и йога")
    ]
    
    // счетчик страниц
    lazy var pageControl: UIPageControl = {
        let pageControl = UIPageControl()
        pageControl.numberOfPages = pages.count
        pageControl.currentPage = 0
            
        pageControl.currentPageIndicatorTintColor = .ypBlack
        pageControl.pageIndicatorTintColor = .ypGray
            
        pageControl.translatesAutoresizingMaskIntoConstraints = false
        return pageControl
    }()
    
    // MARK: - viewDidLoad
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setstartButtun()
        
        //устанавливаем TrackerPageViewController собственным DataSource
        dataSource = self
        delegate = self
        
        if let first = pages.first {
            setViewControllers([first], direction: .forward, animated: true, completion: nil)
            
        // границы pageControl
        view.addSubview(pageControl)
        
        NSLayoutConstraint.activate([
            pageControl.bottomAnchor.constraint(equalTo: startButtun.topAnchor, constant: -24),
            pageControl.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
        }
    }
    
    // MARK: - startButtun
    private func setstartButtun(){
        startButtun.setTitle("Вот это технологии!", for: .normal)
        startButtun.setTitleColor(.ypWhite, for: .normal)
        startButtun.backgroundColor = .ypBlack
        startButtun.layer.cornerRadius = 16
        
        startButtun.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(startButtun)
        
        NSLayoutConstraint.activate([
            startButtun.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            startButtun.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            startButtun.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -50),
            startButtun.heightAnchor.constraint(equalToConstant: 60)
        ])
        startButtun.addTarget(self, action: #selector(startButtunTapped(_:)), for: .touchUpInside)
    }

    @objc private func startButtunTapped(_ sender: UIButton) {
        guard let window = view.window else { return }

        window.rootViewController = TabBarController(
            trackerStore: DataBaseStore.shared.trackerStore,
            trackerCategoryStore: DataBaseStore.shared.trackerCategoryStore,
            trackerRecordStore: DataBaseStore.shared.trackerRecordStore
        )
    }
    
    // MARK: - UIPageViewControllerDataSource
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
    
    // MARK: - UIPageViewControllerDelegate
    // смена индикатора страницы
    func pageViewController(_ pageViewController: UIPageViewController, didFinishAnimating finished: Bool, previousViewControllers: [UIViewController], transitionCompleted completed: Bool) {
            
        if let currentViewController = pageViewController.viewControllers?.first,
           let currentIndex = pages.firstIndex(of: currentViewController) {
            pageControl.currentPage = currentIndex
        }
    }
}

