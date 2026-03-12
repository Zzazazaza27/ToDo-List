import UIKit

final class TodoDetailRouter: TodoDetailRouterProtocol {
    static func createModule(todo: TodoModel) -> UIViewController {
        let view = TodoDetailViewController()
        let presenter = TodoDetailPresenter(todo: todo)
        view.presenter = presenter
        presenter.view = view
        return view
    }
}
