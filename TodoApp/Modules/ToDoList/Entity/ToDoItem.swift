import Foundation

struct ToDoItem: Identifiable, Codable, Equatable {
    let id: Int64
    var title: String
    var details: String
    let createdAt: Date
    var isCompleted: Bool
    var dueDate: Date?
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.string(from: createdAt)
    }
    
    var relativeDate: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter.localizedString(for: createdAt, relativeTo: Date())
    }
}
