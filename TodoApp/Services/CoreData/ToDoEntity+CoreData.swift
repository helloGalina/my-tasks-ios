import Foundation

extension ToDoEntity {

    func toDomain() -> ToDoItem {
        .init(
            id: Int64(Int(id)),
            title: title ?? "",
            details: details ?? "",
            createdAt: createdAt ?? Date(),
            isCompleted: isCompleted,
            dueDate: dueDate
        )
    }
}

