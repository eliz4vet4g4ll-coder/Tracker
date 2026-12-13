import UIKit

enum Weekday: Int, CaseIterable {
    case monday, tuesday, wednesday, thursday, friday, saturday, sunday
    
    var title: String {
        switch self {
        case .monday: return NSLocalizedString("weekday.monday", comment: "Full weekday name (Monday) in the Schedule list")
        case .tuesday: return NSLocalizedString("weekday.tuesday", comment: "Full weekday name (Tuesday) in the Schedule list")
        case .wednesday: return NSLocalizedString("weekday.wednesday", comment: "Full weekday name (Wednesday) in the Schedule list")
        case .thursday: return NSLocalizedString("weekday.thursday", comment: "Full weekday name (Thursday) in the Schedule list")
        case .friday: return NSLocalizedString("weekday.friday", comment: "Full weekday name (Friday) in the Schedule list")
        case .saturday: return NSLocalizedString("weekday.saturday", comment: "Full weekday name (Saturday) in the Schedule list")
        case .sunday: return NSLocalizedString("weekday.sunday", comment: "Full weekday name (Sunday) in the Schedule list")
        }
    }
    
    var shortTitle: String {
        switch self {
        case .monday: return NSLocalizedString("weekday.monday.short", comment: "Short weekday name (Monday) in the schedule subtitle")
        case .tuesday: return NSLocalizedString("weekday.tuesday.short", comment: "Short weekday name (Tuesday) in the schedule subtitle")
        case .wednesday: return NSLocalizedString("weekday.wednesday.short", comment: "Short weekday name (Wednesday) in the schedule subtitle")
        case .thursday: return NSLocalizedString("weekday.thursday.short", comment: "Short weekday name (Thursday) in the schedule subtitle")
        case .friday: return NSLocalizedString("weekday.friday.short", comment: "Short weekday name (Friday) in the schedule subtitle")
        case .saturday: return NSLocalizedString("weekday.saturday.short", comment: "Short weekday name (Saturday) in the schedule subtitle")
        case .sunday: return NSLocalizedString("weekday.sunday.short", comment: "Short weekday name (Sunday) in the schedule subtitle")
        }
    }
}
