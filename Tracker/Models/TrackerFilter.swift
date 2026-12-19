import Foundation


enum TrackerFilter: CaseIterable {
    case all
    case today
    case completed
    case uncompleted

    // названия
    var title: String {
        switch self {
        case .all: return NSLocalizedString("filters.all", comment: "All trackers filter")
        case .today: return NSLocalizedString("filters.today", comment: "Trackers for today filter")
        case .completed: return NSLocalizedString("filters.completed", comment: "Completed trackers filter")
        case .uncompleted: return NSLocalizedString("filters.uncompleted", comment: "Uncompleted trackers filter")
        }
    }

    var isActive: Bool {
        self == .completed || self == .uncompleted
    }
}
