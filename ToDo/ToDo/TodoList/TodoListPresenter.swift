import Foundation
import UIKit

final class TodoListPresenter: TodoListPresenterProtocol {
    weak var view: TodoListViewProtocol?
    var interactor: TodoListInteractorProtocol?
    var router: TodoListRouterProtocol?

    private var currentQuery: String?

    func viewDidLoad() {
        view?.setLoading(true)
        interactor?.loadInitialTodosIfNeeded()
        interactor?.fetchTodos(query: nil)
    }

    func didTapAdd(title: String, description: String?) {
        view?.setLoading(true)
        interactor?.createTodo(title: title, description: description)
    }

    func didSelectTodo(_ todo: TodoModel) {
        guard let view = view as? UIViewController else { return }
        router?.showDetail(todo: todo, from: view)
    }

    func didRequestEdit(todo: TodoModel, title: String, description: String?, completed: Bool) {
        view?.setLoading(true)
        interactor?.updateTodo(todo: todo, title: title, description: description, completed: completed)
    }

    func didRequestDelete(todo: TodoModel) {
        view?.setLoading(true)
        interactor?.deleteTodo(todo: todo)
    }

    func didRequestShare(todo: TodoModel) {
        guard let view = view as? UIViewController else { return }
        let text = [todo.title, todo.description].compactMap { $0 }.joined(separator: "\n")
        router?.presentShare(text: text, from: view)
    }

    func didUpdateSearchText(_ text: String) {
        currentQuery = text
        interactor?.fetchTodos(query: text)
    }

    func didToggleCompleted(todo: TodoModel) {
        view?.setLoading(true)
        interactor?.toggleCompleted(todo: todo)
    }
}

extension TodoListPresenter: TodoListInteractorOutputProtocol {
    func didLoad(todos: [TodoModel]) {
        view?.setLoading(false)
        view?.showTodos(todos)
    }

    func didFail(error: Error) {
        view?.setLoading(false)
        view?.showError(error.localizedDescription)
    }

    func didSetLoading(_ isLoading: Bool) {
        view?.setLoading(isLoading)
    }
}
