import CoreData

final class ToDoStorage {
    
    private let stack: CoreDataStack
    
    init(stack: CoreDataStack = .shared) {
        self.stack = stack
    }
    
    func fetchTasks(completion: @escaping ([ToDoItem]) -> Void) {
        let context = stack.viewContext
        let request: NSFetchRequest<ToDoEntity> = ToDoEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        
        context.perform {
            do {
                let entities = try context.fetch(request)
                let items = entities.map { $0.toDomain() }
                DispatchQueue.main.async {
                    completion(items)
                }
            } catch {
                print("Fetch error: \(error)")
                DispatchQueue.main.async {
                    completion([])
                }
            }
        }
    }
    
    func saveInitialTasks(_ tasks: [ToDoItem], completion: @escaping () -> Void) {
        let context = stack.newBackgroundContext()
        context.perform {
            let deleteRequest: NSFetchRequest<NSFetchRequestResult> = ToDoEntity.fetchRequest()
            let batchDelete = NSBatchDeleteRequest(fetchRequest: deleteRequest)
            _ = try? context.execute(batchDelete)
            
            for task in tasks {
                let entity = ToDoEntity(context: context)
                entity.id = task.id
                entity.title = task.title
                entity.details = task.details
                entity.createdAt = task.createdAt
                entity.isCompleted = task.isCompleted
                entity.dueDate = task.dueDate
            }
            
            do {
                try context.save()
                DispatchQueue.main.async { completion() }
            } catch {
                print("Save initial error: \(error)")
                DispatchQueue.main.async { completion() }
            }
        }
    }
    
    func createTask(title: String, details: String, dueDate: Date? = nil, completion: @escaping () -> Void) {
        let context = stack.newBackgroundContext()
        context.perform {
            let entity = ToDoEntity(context: context)
            entity.id = Int64(Date().timeIntervalSince1970 * 1000) + Int64.random(in: 0...999)
            entity.title = title
            entity.details = details
            entity.createdAt = Date()
            entity.isCompleted = false
            entity.dueDate = dueDate
            
            do {
                try context.save()
                DispatchQueue.main.async { completion() }
            } catch {
                print("Create error: \(error)")
                DispatchQueue.main.async { completion() }
            }
        }
    }
    
    func deleteTask(id: Int64, completion: @escaping () -> Void) {
        let context = stack.newBackgroundContext()
        context.perform {
            let request: NSFetchRequest<ToDoEntity> = ToDoEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %lld", id)
            
            do {
                if let entity = try context.fetch(request).first {
                    context.delete(entity)
                    print("Storage: deleted entity id \(id)")
                    try context.save()
                } else {
                    print("Storage: entity not found for delete id \(id)")
                }
                DispatchQueue.main.async { completion() }
            } catch {
                print("Storage delete error: \(error)")
                DispatchQueue.main.async { completion() }
            }
        }
    }
    
    func toggleTask(id: Int64, completion: @escaping () -> Void) {
        let context = stack.newBackgroundContext()
        context.perform {
            let request: NSFetchRequest<ToDoEntity> = ToDoEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %lld", id)
            
            do {
                if let entity = try context.fetch(request).first {
                    entity.isCompleted.toggle()
                    print("Storage: toggled isCompleted to \(entity.isCompleted) for id \(id)")
                    try context.save()
                } else {
                    print("Storage: entity not found for id \(id)")
                }
                DispatchQueue.main.async { completion() }
            } catch {
                print("Storage toggle error: \(error)")
                DispatchQueue.main.async { completion() }
            }
        }
    }
    
    func searchTasks(text: String, completion: @escaping ([ToDoItem]) -> Void) {
        let context = stack.viewContext
        let request: NSFetchRequest<ToDoEntity> = ToDoEntity.fetchRequest()
        if !text.isEmpty {
            request.predicate = NSPredicate(format: "title CONTAINS[cd] %@", text)
        }
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        
        context.perform {
            do {
                let entities = try context.fetch(request)
                let items = entities.map { $0.toDomain() }
                DispatchQueue.main.async {
                    completion(items)
                }
            } catch {
                print("Search error: \(error)")
                DispatchQueue.main.async { completion([]) }
            }
        }
    }
    
    func updateTask(item: ToDoItem, completion: @escaping () -> Void) {
        let context = stack.newBackgroundContext()
        context.perform {
            let request: NSFetchRequest<ToDoEntity> = ToDoEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %lld", item.id)
            
            do {
                guard let entity = try context.fetch(request).first else {
                    print("Update: entity not found for id \(item.id)")
                    DispatchQueue.main.async { completion() }
                    return
                }
                
                entity.title = item.title
                entity.details = item.details
                entity.isCompleted = item.isCompleted
                entity.createdAt = item.createdAt
                entity.dueDate = item.dueDate
                
                try context.save()
                print("Update: successfully updated id \(item.id)")
                
                DispatchQueue.main.async { completion() }
            } catch {
                print("Update error: \(error)")
                DispatchQueue.main.async { completion() }
            }
        }
    }
}
