import Foundation

final class TodoDetailPresenter: TodoDetailPresenterProtocol {
    weak var view: TodoDetailViewProtocol?

    private let todo: TodoModel

    init(todo: TodoModel) {
        self.todo = todo
    }

    func viewDidLoad() {
        view?.show(todo: todo)
    }
}
