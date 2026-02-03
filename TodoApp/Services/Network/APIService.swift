import Foundation

final class APIService {
    
    func loadTodos(completion: @escaping (Result<[ToDoItem], Error>) -> Void) {
        
        let url = URL(string: "https://dummyjson.com/todos")!
        
        URLSession.shared.dataTask(with: url) { data, _, error in
            
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(URLError(.badServerResponse)))
                return
            }
            
            do {
                let response = try JSONDecoder().decode(TodosResponse.self, from: data)
                let items = response.todos.map {
                    ToDoItem(
                        id: Int64($0.id),
                        title: $0.todo,
                        details: "",
                        createdAt: Date(),
                        isCompleted: $0.completed,
                        dueDate: nil
                    )
                }
                
                completion(.success(items))
                
            } catch {
                completion(.failure(error))
            }
            
        }.resume()
    }
}

nonisolated struct TodosResponse: Decodable {
    let todos: [TodoDTO]
}

nonisolated struct TodoDTO: Decodable {
    let id: Int
    let todo: String
    let completed: Bool
}
