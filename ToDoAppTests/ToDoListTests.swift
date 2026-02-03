import XCTest
import CoreData
@testable import TodoApp

final class ToDoStorageTests: XCTestCase {
    
    var storage: ToDoStorage!
    var container: NSPersistentContainer!
    
    override func setUp() {
        super.setUp()
        
        container = NSPersistentContainer(name: "ToDoModel")
        let description = NSPersistentStoreDescription()
        description.type = NSInMemoryStoreType
        container.persistentStoreDescriptions = [description]
        
        let loadExpectation = expectation(description: "Load persistent stores")
        container.loadPersistentStores { _, error in
            if let error = error {
                XCTFail("Не удалось загрузить in-memory store: \(error)")
            }
            loadExpectation.fulfill()
        }
        wait(for: [loadExpectation], timeout: 5.0)
        
        let testStack = CoreDataStack()
        testStack.container = container
        
        storage = ToDoStorage(stack: testStack)
    }
    
    override func tearDown() {
        storage = nil
        container = nil
        super.tearDown()
    }
    
    func testCreateAndFetchTask() {
        let expectation = XCTestExpectation(description: "Task created and fetched")
        
        storage.createTask(title: "Test Task", details: "Test Description", dueDate: nil) {
            self.storage.fetchTasks { tasks in
                XCTAssertEqual(tasks.count, 1, "Должна создаться ровно 1 задача")
                XCTAssertEqual(tasks.first?.title, "Test Task")
                XCTAssertEqual(tasks.first?.details, "Test Description")
                XCTAssertFalse(tasks.first!.isCompleted)
                expectation.fulfill()
            }
        }
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testToggleTask() {
        let expectation = XCTestExpectation(description: "Task toggled")
        
        storage.createTask(title: "Toggle Test", details: "") {
            self.storage.fetchTasks { tasks in
                guard let task = tasks.first else {
                    XCTFail("Задача не создалась")
                    expectation.fulfill()
                    return
                }
                
                self.storage.toggleTask(id: task.id) {
                    self.storage.fetchTasks { updated in
                        XCTAssertEqual(updated.count, 1)
                        XCTAssertTrue(updated.first!.isCompleted)
                        expectation.fulfill()
                    }
                }
            }
        }
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testDeleteTask() {
        let expectation = XCTestExpectation(description: "Task deleted")
        
        storage.createTask(title: "Delete Test", details: "") {
            self.storage.fetchTasks { tasks in
                guard let task = tasks.first else {
                    XCTFail("Задача не создалась")
                    expectation.fulfill()
                    return
                }
                
                self.storage.deleteTask(id: task.id) {
                    self.storage.fetchTasks { updated in
                        XCTAssertEqual(updated.count, 0, "Задача должна быть удалена")
                        expectation.fulfill()
                    }
                }
            }
        }
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testUpdateTask() {
        let expectation = XCTestExpectation(description: "Task updated")
        
        storage.createTask(title: "Old Title", details: "Old Desc") {
            self.storage.fetchTasks { tasks in
                guard let task = tasks.first else {
                    XCTFail("Задача не создалась")
                    expectation.fulfill()
                    return
                }
                
                var updatedItem = task
                updatedItem.title = "New Title"
                updatedItem.details = "New Desc"
                updatedItem.isCompleted = true
                
                self.storage.updateTask(item: updatedItem) {
                    self.storage.fetchTasks { fetched in
                        XCTAssertEqual(fetched.count, 1)
                        XCTAssertEqual(fetched.first?.title, "New Title")
                        XCTAssertEqual(fetched.first?.details, "New Desc")
                        XCTAssertTrue(fetched.first!.isCompleted)
                        expectation.fulfill()
                    }
                }
            }
        }
        
        wait(for: [expectation], timeout: 5.0)
    }
    
    func testSearchTasks() {
        let expectation = XCTestExpectation(description: "Tasks searched")
        
        storage.createTask(title: "Buy milk", details: "") {
            self.storage.createTask(title: "Call mom", details: "") {
                self.storage.searchTasks(text: "milk") { results in
                    XCTAssertEqual(results.count, 1, "Должна найтись только одна задача с 'milk'")
                    XCTAssertEqual(results.first?.title, "Buy milk")
                    expectation.fulfill()
                }
            }
        }
        
        wait(for: [expectation], timeout: 5.0)
    }
}
