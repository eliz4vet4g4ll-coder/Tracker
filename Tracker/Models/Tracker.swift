import UIKit


struct Tracker{
    let id: UUID
    let name: String
    let color: UIColor
    let emoji: String
    let schedule: Set<Weekday>

    
    init(id: UUID = UUID(), name: String, color: UIColor, emoji: String, schedule: Set<Weekday>) {
        self.id = id
        self.name = name
        self.color = color
        self.emoji = emoji
        self.schedule = schedule
    }
}
