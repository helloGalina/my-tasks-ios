import Foundation
import Combine

@MainActor
final class ToDoListPresenter: ObservableObject, ToDoListInteractorOutput {
    
    @Published var filteredItems: [ToDoItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    
    // Для сортировки и фильтра
    @Published var sortByDateDescending: Bool = true
    @Published var showOnlyIncomplete: Bool = false
    
    private var allItems: [ToDoItem] = []
    
    var interactor: ToDoListInteractorInput?
    var router: ToDoListRouter?
    
    func viewDidLoad() {
        isLoading = true
        interactor?.loadTasks()
    }
    
    func didTapAdd(title: String, details: String, dueDate: Date?) {
        interactor?.addTask(title: title, details: details, dueDate: dueDate)
    }
    
    func didTapToggle(item: ToDoItem) {
        interactor?.toggleTask(item)
    }
    
    func didTapDelete(id: Int64) {
        interactor?.deleteTask(id: id)
    }
    
    func didSearch(text: String) {
        interactor?.search(text: text)
    }
    
    func didTapUpdate(item: ToDoItem) {
        interactor?.updateTask(item: item)
    }
    
    func didLoad(tasks: [ToDoItem]) {
        isLoading = false
        allItems = tasks
        applySort()
        errorMessage = nil
    }
    
    func didFail(error: Error) {
        isLoading = false
        errorMessage = error.localizedDescription
    }
    
    func applySort() {
        var result = allItems
        
        // Фильтр "только невыполненные"
        if showOnlyIncomplete {
            result = result.filter { !$0.isCompleted }
        }
        
        // Сортировка по дате создания
        result.sort { a, b in
            sortByDateDescending ? a.createdAt > b.createdAt : a.createdAt < b.createdAt
        }
        
        filteredItems = result
    }
    
    func sortByDueDate() {
        var result = allItems
        
        if showOnlyIncomplete {
            result = result.filter { !$0.isCompleted }
        }
        
        result.sort { a, b in
            switch (a.dueDate, b.dueDate) {
            case (nil, nil): return a.createdAt > b.createdAt
            case (nil, _):   return false
            case (_, nil):   return true
            case let (da?, db?): return da < db
            }
        }
        
        filteredItems = result
    }
}
