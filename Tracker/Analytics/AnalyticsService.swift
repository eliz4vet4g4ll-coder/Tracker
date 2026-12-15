import Foundation
import AppMetricaCore

enum AnalyticsEvent: String {
    case open    // экран открылся
    case close   // экран закрылся
    case click   // нажали на кнопку
}

enum AnalyticsScreen: String {
    case main = "Main"
}

enum AnalyticsItem: String {
    case addTrack = "add_track"
    case track
    case filter
    case edit
    case delete
}

// MARK: - AnalyticsService
// отправляет события в AppMetrica и дублирует их в консоль
final class AnalyticsService {

    // MARK: - Constants
    private enum Constants {
        static let eventName = "ui_event"   // общее имя для всех событий в AppMetrica
    }

    // MARK: - Public Methods
    func report(event: AnalyticsEvent, screen: AnalyticsScreen, item: AnalyticsItem? = nil) {
        var parameters: [AnyHashable: Any] = [
            "event": event.rawValue,
            "screen": screen.rawValue
        ]
        if let item {
            parameters["item"] = item.rawValue   // для open и close item не отправляем
        }

        print("Analytics: \(parameters)")

        AppMetrica.reportEvent(name: Constants.eventName, parameters: parameters) { error in
            print("Analytics: ошибка отправки — \(error.localizedDescription)")
        }
    }
}
