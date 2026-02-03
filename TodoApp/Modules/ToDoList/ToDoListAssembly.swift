import SwiftUI

enum ToDoListAssembly {
    
    static func build() -> some View {
        let api = APIService()
        let stack = CoreDataStack.shared
        let storage = ToDoStorage(stack: stack)
        
        let interactor = ToDoListInteractor(api: api, storage: storage)
        let presenter = ToDoListPresenter()
        let router = ToDoListRouter()
        
        let view = ToDoListView(presenter: presenter)
        
        presenter.interactor = interactor
        presenter.router = router
        
        interactor.output = presenter
        
        return view
    }
}
