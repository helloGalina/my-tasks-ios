import Foundation

final class ToDoListInteractor: ToDoListInteractorInput {
    
    weak var output: ToDoListInteractorOutput?
    
    private let api: APIService
    private let storage: ToDoStorage
    
    init(api: APIService, storage: ToDoStorage) {
        self.api = api
        self.storage = storage
    }
    
    func loadTasks() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            
            let hasLoaded = UserDefaults.standard.bool(forKey: "initialTodosLoaded")
            
            if hasLoaded {
                self.storage.fetchTasks { tasks in
                    self.output?.didLoad(tasks: tasks)
                }
            } else {
                self.api.loadTodos { result in
                    switch result {
                    case .success(let apiTasks):
                        self.storage.saveInitialTasks(apiTasks) {
                            UserDefaults.standard.set(true, forKey: "initialTodosLoaded")
                            self.storage.fetchTasks { tasks in
                                self.output?.didLoad(tasks: tasks)
                            }
                        }
                        
                    case .failure(let error):
                        self.output?.didFail(error: error)
                        self.storage.fetchTasks { tasks in
                            self.output?.didLoad(tasks: tasks)
                        }
                    }
                }
            }
        }
    }
    
    func addTask(title: String, details: String, dueDate: Date?) {
        storage.createTask(title: title, details: details, dueDate: dueDate) { [weak self] in
            self?.storage.fetchTasks { tasks in
                self?.output?.didLoad(tasks: tasks)
            }
        }
    }
    
    func toggleTask(_ item: ToDoItem) {
        storage.toggleTask(id: item.id) { [weak self] in
            self?.storage.fetchTasks { tasks in
                self?.output?.didLoad(tasks: tasks)
            }
        }
    }
    
    func deleteTask(id: Int64) {
        storage.deleteTask(id: id) { [weak self] in
            self?.storage.fetchTasks { tasks in
                self?.output?.didLoad(tasks: tasks)
            }
        }
    }
    
    func search(text: String) {
        storage.searchTasks(text: text) { [weak self] results in
            self?.output?.didLoad(tasks: results)
        }
    }
    
    func updateTask(item: ToDoItem) {
        storage.updateTask(item: item) { [weak self] in
            self?.storage.fetchTasks { tasks in
                self?.output?.didLoad(tasks: tasks)
            }
        }
    }
}
