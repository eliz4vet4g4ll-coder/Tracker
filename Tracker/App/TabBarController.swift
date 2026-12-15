import UIKit

final class TabBarController: UITabBarController {

    // MARK: - Private Properties

    // сторы приходят из AppDelegate — сам TabBar про Core Data ничего не знает
    private let trackerStore: TrackerStore
    private let trackerCategoryStore: TrackerCategoryStore
    private let trackerRecordStore: TrackerRecordStore

    // MARK: - Initialization

    init(
        trackerStore: TrackerStore,
        trackerCategoryStore: TrackerCategoryStore,
        trackerRecordStore: TrackerRecordStore
    ) {
        self.trackerStore = trackerStore
        self.trackerCategoryStore = trackerCategoryStore
        self.trackerRecordStore = trackerRecordStore
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        let trackers = UINavigationController(rootViewController: MainScreenViewController(
            trackerStore: trackerStore,
            trackerCategoryStore: trackerCategoryStore,
            trackerRecordStore: trackerRecordStore
        ))
        trackers.tabBarItem = UITabBarItem(
            title: NSLocalizedString("tabBar.trackers", comment: "Title of the Trackers tab in the tab bar"),
            image: UIImage(systemName: "record.circle.fill"),
            selectedImage: nil
        )

        let statistics = UINavigationController(rootViewController: StatisticsViewController(
            trackerRecordStore: trackerRecordStore
        ))
        statistics.tabBarItem = UITabBarItem(
            title: NSLocalizedString("tabBar.statistics", comment: "Title of the Statistics tab in the tab bar"),
            image: UIImage(systemName: "hare.fill"),
            selectedImage: nil
        )

        viewControllers = [trackers, statistics]
    }
}
