import UIKit

final class TodoListRouter: TodoListRouterProtocol {
    static func createModule() -> UIViewController {
        let view = TodoListViewController()
        let presenter = TodoListPresenter()
        let interactor = TodoListInteractor()
        let router = TodoListRouter()

        view.presenter = presenter

        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router

        interactor.output = presenter

        let nav = UINavigationController(rootViewController: view)
        return nav
    }

    func showDetail(todo: TodoModel, from view: UIViewController) {
        let vc = TodoDetailRouter.createModule(todo: todo)
        view.navigationController?.pushViewController(vc, animated: true)
    }

    func presentShare(text: String, from view: UIViewController) {
        let activity = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        if let popover = activity.popoverPresentationController {
            popover.sourceView = view.view
            popover.sourceRect = CGRect(x: view.view.bounds.midX, y: view.view.bounds.midY, width: 1, height: 1)
        }
        view.present(activity, animated: true)
    }
}
