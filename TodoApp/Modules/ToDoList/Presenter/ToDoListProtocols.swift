import Foundation

// MARK: - View → Presenter
protocol ToDoListViewOutput: AnyObject {
    func viewDidLoad()
    func didTapAdd(title: String, details: String, dueDate: Date?)
    func didTapDelete(id: Int64)
    func didTapToggle(item: ToDoItem)
    func didSearch(text: String)
    func didTapUpdate(item: ToDoItem)
}

// MARK: - Presenter → Interactor
protocol ToDoListInteractorInput: AnyObject {
    func loadTasks()
    func addTask(title: String, details: String, dueDate: Date?)
    func deleteTask(id: Int64)
    func toggleTask(_ item: ToDoItem)
    func search(text: String)
    func updateTask(item: ToDoItem)
}

// MARK: - Interactor → Presenter
protocol ToDoListInteractorOutput: AnyObject {
    func didLoad(tasks: [ToDoItem])
    func didFail(error: Error)
}
