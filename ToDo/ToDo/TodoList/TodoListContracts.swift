import Foundation
import UIKit

protocol TodoListViewProtocol: AnyObject {
    func showTodos(_ todos: [TodoModel])
    func showError(_ message: String)
    func setLoading(_ isLoading: Bool)
}

protocol TodoListPresenterProtocol: AnyObject {
    func viewDidLoad()
    func didTapAdd(title: String, description: String?)
    func didSelectTodo(_ todo: TodoModel)
    func didRequestEdit(todo: TodoModel, title: String, description: String?, completed: Bool)
    func didRequestDelete(todo: TodoModel)
    func didRequestShare(todo: TodoModel)
    func didUpdateSearchText(_ text: String)
    func didToggleCompleted(todo: TodoModel)
}

protocol TodoListInteractorProtocol: AnyObject {
    func loadInitialTodosIfNeeded()
    func fetchTodos(query: String?)
    func createTodo(title: String, description: String?)
    func updateTodo(todo: TodoModel, title: String, description: String?, completed: Bool)
    func deleteTodo(todo: TodoModel)
    func toggleCompleted(todo: TodoModel)
}

protocol TodoListInteractorOutputProtocol: AnyObject {
    func didLoad(todos: [TodoModel])
    func didFail(error: Error)
    func didSetLoading(_ isLoading: Bool)
}

protocol TodoListRouterProtocol: AnyObject {
    static func createModule() -> UIViewController

    func showDetail(todo: TodoModel, from view: UIViewController)
    func presentShare(text: String, from view: UIViewController)
}
